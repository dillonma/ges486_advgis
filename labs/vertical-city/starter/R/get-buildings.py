"""Optional transport only: read one Overture release partition, not the world."""
from pathlib import Path
import pyarrow.dataset as ds
import pyarrow.fs as fs
from overturemaps.writers import GeoJSONWriter

release = "2026-12-16.0"
shard = "part-00055-05f18674-0ba3-5f71-b210-49ac9fb951e7-c000.zstd.parquet"
path = f"overturemaps-us-west-2/release/{release}/theme=buildings/type=building/{shard}"
west,south,east,north = -76.63,39.27,-76.57,39.31
target = Path("input/baltimore.geojson")
if not Path("VerticalCity.Rproj").is_file() or target.exists():
    raise SystemExit("Start in VerticalCity and move any previous input/baltimore.geojson first.")
target.parent.mkdir(exist_ok=True)
store = fs.S3FileSystem(anonymous=True,region="us-west-2",connect_timeout=10,request_timeout=40)
data = ds.dataset(path,filesystem=store,format="parquet")
mask = ((ds.field("bbox","xmin") < east) & (ds.field("bbox","xmax") > west) &
        (ds.field("bbox","ymin") < north) & (ds.field("bbox","ymax") > south))
cols = ["id","geometry","sources","height","num_floors","is_underground","has_parts","subtype"]
n = 0
temp = target.with_suffix(".partial")
with GeoJSONWriter(str(temp)) as out:
    for batch in data.to_batches(columns=cols,filter=mask):
        out.write_batch(batch)
        n += batch.num_rows
if n != 43203:
    raise ValueError("Unexpected release count. Use the archive and report the difference.")
temp.rename(target)
print(release, n, "candidate buildings in", target)
