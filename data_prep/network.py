"""Stage an Overture walking proxy. Run from course root with two downloaded shards.
python data_prep/network.py /path/to/26.parquet /path/to/27.parquet
Then run Rscript data_prep/network.R. No acquisition during student renders.
"""
from pathlib import Path
import sys, csv
import duckdb
from shapely import from_wkb, transform
from shapely.ops import substring
from shapely.geometry import LineString
from pyproj import Transformer

if len(sys.argv) != 3 or [Path(s).stat().st_size for s in sys.argv[1:]] != [626339760,538331831]:
    raise ValueError("Use release 2026-12-16.0, parts 26 and 27 in order")
project = Transformer.from_crs(4326,26985,always_xy=True).transform
con = duckdb.connect(config={"threads":2})
roads = con.execute("""
 SELECT id, geometry, class, connectors, access_restrictions
 FROM read_parquet(?)
 WHERE bbox.xmin >= -76.638 AND bbox.xmax <= -76.58
 AND bbox.ymin >= 39.277 AND bbox.ymax <= 39.315
 AND subtype = 'road' AND class IN ('footway','path','pedestrian','residential',
 'living_street','tertiary','secondary','unclassified','steps')
 ORDER BY id""",[sys.argv[1:]]).fetchall()
nodes = {}
stage = Path("Network-stage")
stage.mkdir()
with (stage/"edges.csv").open("w",newline="") as f:
    out = csv.writer(f)
    out.writerow(["start","end","way","kind","wkt"])
    for gid, blob, kind, junctions, rules in roads:
        if not junctions: continue
        if any(r["access_type"] != "allowed" and
               (not (m := (r["when"] or {}).get("mode")) or "foot" in m) for r in rules or []):
            continue
        geom = transform(from_wkb(blob), project, interleaved=False)
        junctions.sort(key=lambda j:j["at"])
        for a,b in zip(junctions, junctions[1:]):
            if b["at"] <= a["at"] or a["connector_id"] == b["connector_id"]: continue
            sub = substring(geom,a["at"],b["at"],normalized=True)
            pts = list(sub.coords)
            for k,j in [(0,a),(-1,b)]:
                # One position per connector ID. Never connect by apparent line crossings.
                pt = nodes.setdefault(j["connector_id"],pts[k])
                pts[k] = pt
            edge = LineString(pts)
            if edge.length > 0.01:
                out.writerow([a["connector_id"],b["connector_id"],gid,kind,edge.wkt])
