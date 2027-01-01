"""Run from any directory: python tools/build.py. Only generated docs are replaced."""
from pathlib import Path
from html.parser import HTMLParser
from urllib.parse import unquote, urlsplit
import re
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import subprocess, shutil, tempfile, os

ROOT = Path(__file__).resolve().parents[1]
os.chdir(ROOT)


class Page(HTMLParser):
    """Collect local targets without adding a dependency to the build."""
    def __init__(self, path):
        super().__init__()
        self.ids, self.links = set(), []
        self.feed(path.read_text(encoding="utf-8"))
        self.close()

    def handle_starttag(self, tag, attrs):
        data = dict(attrs)
        if data.get("id"):
            self.ids.add(data["id"])
        for attr in ("href", "src"):
            if data.get(attr):
                self.links.append(data[attr])


def check_links(site):
    pages = {p.resolve(): Page(p) for p in site.rglob("*.html")}
    count = 0
    for path, page in pages.items():
        for link in page.links:
            url = urlsplit(link)
            if url.scheme or url.netloc:
                continue
            target = (path.parent / unquote(url.path)).resolve() if url.path else path
            if target.is_dir():
                target /= "index.html"
            if site.resolve() not in target.parents or not target.is_file():
                raise ValueError(f"Missing or nonportable link: {path}: {link}")
            if url.fragment and target in pages and unquote(url.fragment) not in pages[target].ids:
                raise ValueError(f"Missing anchor: {path}: {link}")
            count += 1
    print(f"Checked {count} local references across {len(pages)} HTML pages.")


private = re.compile(r"\.(?:pptx?|pptm|ppsx?)\b|(?:^|/)slides/|ges486_advgis_instructor|presenter view|return to slide", re.I)

def check_release(path, contents=None):
    if private.search(str(path)) or (contents and private.search(contents)):
        raise ValueError(f"Teaching materials or link in public release: {path}")

for path in ROOT.rglob("*"):
    if path.relative_to(ROOT).parts[0] not in {".git", "docs", ".quarto"} and path.is_file():
        check_release(path.relative_to(ROOT))

packets = {"Portfolio":"lab01", "Tenure":"lab02", "Housing":"lab03", "VerticalCity":"vertical-city", "Heat":"lab07", "Patterns":"lab09", "Network":"network"}
Path("downloads").mkdir(exist_ok=True)
for name, lab in packets.items():
    source = Path("labs", lab, "starter")
    if name == "Network":
        assert all((source / f).is_file() for f in ("network.qmd","Network.Rproj","data/walk.gpkg"))
    if name == "Heat":
        assert all((source / f).is_file() for f in (
            "R/get-series.R","data/scene.tif","data/scene-0801.tif","data/scene-0825.tif",
            "data/scene.json","data/scene-0801.json","data/scene-0825.json",
            "data/restart.tif","data/restart-series.tif","lab07.qmd","lab08.qmd"))
    if name == "Patterns":
        assert not list((source / "input").glob("*.csv")), "Do not package student inputs"
        assert all((source / f).is_file() for f in ("R/prepare.R","lab09.qmd","lab10.qmd","data/restart.csv","data/tracts.gpkg"))
    if name == "Housing":
        assert not list((source / "input").glob("*.csv")), "Do not package student inputs"
        assert all((source / f"lab0{k}.qmd").is_file() for k in (3,4,5))
    with ZipFile(f"downloads/{name}.zip","w") as z:
        for f in sorted(source.rglob("*")):
            rel = f.relative_to(source)
            if not f.is_file() or any(p.startswith(".") for p in rel.parts):
                continue
            if rel.parts[0] == "input" and f.name != "README.md":
                raise ValueError(f"Do not ship local inputs: {rel}")
            if f.suffix not in {".Rproj",".qmd",".md",".csv",".geojson",".yml",".lua",".typ",".json",".R",".gpkg",".tif"} and f.name != "LICENSE" and rel.as_posix() != "R/get-buildings.py":
                continue
            if rel.parts[0] == "output" or "_files" in str(rel):
                continue
            entry = ZipInfo(name+"/"+rel.as_posix())
            entry.external_attr = 0o100644 << 16
            z.writestr(entry,f.read_bytes(),compress_type=ZIP_DEFLATED)

# A clean render omits legacy, notebook outputs, teaching keys and old search data.
with tempfile.TemporaryDirectory() as tmp:
    dest = Path(tmp)/"course"
    dest.mkdir()
    for f in ["_quarto.yml","_variables.yml","index.qmd","styles.css"]:
        shutil.copy2(f,dest)
    for d in ["syllabus","schedule","readings","resources","labs","project","downloads","assets"]:
        shutil.copytree(d,dest/d,ignore=shutil.ignore_patterns("starter",".DS_Store",".quarto",".Rproj.user"))
    subprocess.run(["quarto","render"],cwd=dest,check=True)
    site = dest/"docs"
    (site/".nojekyll").touch()
    check_links(site)
    for path in site.rglob("*"):
        if not path.is_file():
            continue
        check_release(path, path.read_text() if path.suffix in {".html", ".json"} else None)
        if path.suffix == ".zip":
            if path.stem not in packets:
                raise ValueError(f"Unexpected download: {path}")
            with ZipFile(path) as z:
                for entry in z.namelist():
                    check_release(entry, z.read(entry).decode() if entry.endswith((".md", ".qmd", ".R", ".py")) else None)
    for p in ["index.html","syllabus/index.html","labs/index.html","project/index.html",
              "schedule/index.html","readings/index.html","resources/index.html",
              "assets/source-sans-pro-regular.woff","assets/source-sans-pro-semibold.woff",
              "labs/lab01/index.html","labs/lab02/index.html",
              "labs/lab03/index.html","labs/lab04/index.html","labs/lab05/index.html",
              "labs/vertical-city/index.html","labs/vertical-city/acquire.html","labs/network/index.html","labs/lab07/index.html","labs/lab08/index.html",
              "labs/lab09/index.html","labs/lab10/index.html","project/studio.html","search.json"]:
        assert (site/p).is_file(), p
    for name in packets:
        p = Path("downloads", name + ".zip")
        assert p.read_bytes()==(site/p).read_bytes(),p
    if Path("docs").exists():
        if not (Path("docs")/"search.json").is_file():
            raise RuntimeError("Unexpected docs contents. Inspect before replacing generated output.")
        if (subprocess.run(["git","rev-parse","--verify","--quiet","HEAD"],
                           stdout=subprocess.DEVNULL).returncode == 0 and
                subprocess.run(["git","diff","--quiet","HEAD","--","docs"]).returncode):
            print("Note: rebuilding generated output in docs. Never edit the HTML by hand.")
        shutil.rmtree("docs")
    shutil.copytree(site,"docs")
