"""Rebuild the frozen teaching extract, not needed to complete the labs.

Usage: python data_prep/extract.py [path-to-downloaded-shard.parquet]
Tested with duckdb 2.0.1 (native GeoParquet), pyproj 3.8.0, shapely 2.2.0.
The Overture release is time-limited upstream. The archived GeoJSON is canonical.
"""
from pathlib import Path
import hashlib, json, sys, tempfile, urllib.request
import duckdb
from pyproj import Transformer
from shapely import from_wkb, geometry, transform
from shapely.geometry import box

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "labs" / "vertical-city" / "starter" / "data"
URL = ("https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com/release/"
       "2026-12-16.0/theme=buildings/type=building/"
       "part-00055-05f18674-0ba3-5f71-b210-49ac9fb951e7-c000.zstd.parquet")
CENTRES = {"Downtown": (-76.6141,39.2896), "Harbor East": (-76.6001,39.2825),
           "Upper Fells Point": (-76.5900,39.2895)}
project = Transformer.from_crs(4326,26985,always_xy=True).transform
windows = {}
for name, coords in CENTRES.items():
    x, y = project(*coords)
    windows[name] = box(x-300,y-300,x+300,y+300)

def extract(path):
    if path.stat().st_size != 712821109:
        raise ValueError("Unexpected release shard size")
    rows = duckdb.connect().execute("""
        SELECT id, geometry, height, num_floors, subtype, sources, has_parts
        FROM read_parquet(?)
        WHERE bbox.xmax >= -76.63 AND bbox.xmin <= -76.57
          AND bbox.ymax >= 39.27 AND bbox.ymin <= 39.31
          AND NOT coalesce(is_underground, false)
        ORDER BY id
    """, [str(path)]).fetchall()
    features = []
    for fid, wkb, h, floors, subtype, sources, parts in rows:
        geom = from_wkb(wkb)
        projected = transform(geom, project, interleaved=False)
        if not any(b.contains(projected.representative_point()) for b in windows.values()):
            continue
        providers = {s["property"]:s["dataset"] for s in sources}
        base = providers.get("", "Unspecified")
        props = dict(id=fid,height_m=h,floors=floors,subtype=subtype,has_parts=parts,
                     footprint_src=base,height_src=providers.get("/properties/height",base) if h else None)
        features.append(dict(type="Feature",properties=props,geometry=geometry.mapping(geom)))
    OUT.mkdir(parents=True,exist_ok=True)
    target = OUT / "buildings.geojson"
    target.write_text(json.dumps(dict(type="FeatureCollection",features=features),
                      separators=(",",":"), allow_nan=False)+"\n",encoding="utf8")
    print(len(features), "footprints.", hashlib.sha256(target.read_bytes()).hexdigest())

if __name__ == "__main__":
    if len(sys.argv)>1:
        extract(Path(sys.argv[1]))
    else:
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp)/"shard.parquet"
            urllib.request.urlretrieve(URL,p)
            extract(p)
