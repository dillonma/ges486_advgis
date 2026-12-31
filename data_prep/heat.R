# From the course root, run Rscript data_prep/heat.R [directory of raw Census files]
# to stage a NEW candidate in a temporary build folder. The tracked class set
# changes only when the maintainer deliberately copies a reviewed snapshot.
suppressPackageStartupMessages({library(sf); library(terra)})
source("labs/lab07/starter/R/acquire.R")
arg <- commandArgs(trailingOnly = TRUE)
local <- if (length(arg)) arg[1] else tempdir()
stage <- tempfile("Heat-", tmpdir = getwd())
dir.create(stage)
fetch <- function(filename, url) {
  path <- file.path(local, filename)
  if (!file.exists(path)) get_file(url, path)
  path
}
src <- refresh_scene(dest = stage)
out <- dirname(src)
bg_path <- fetch("md-bg.zip", "https://www2.census.gov/geo/tiger/TIGER2024/BG/tl_2024_24_bg.zip")
pop_path <- fetch("b01003.dat", paste0("https://www2.census.gov/programs-surveys/acs/summary_file/",
   "2024/table-based-SF/data/5YRData/acsdt5y2024-b01003.dat"))
bg <- st_read(paste0("/vsizip/", normalizePath(bg_path, winslash = "/")), quiet = TRUE)
bg <- st_transform(bg[bg$COUNTYFP == "510", "GEOID"], 32618)
bg <- bg[order(bg$GEOID), ]
pop <- read.delim(text = grep("^1500000US24510[0-9]{7}[|]", readLines(pop_path),
                              value = TRUE), sep = "|", header = FALSE,
                  col.names = c("id", "population", "pop_moe"))
pop$id <- sub("^1500000US", "", pop$id)
stopifnot(nrow(bg) == 618, !anyDuplicated(pop$id), !anyDuplicated(bg$GEOID),
          setequal(bg$GEOID, pop$id), all(pop$population >= 0), all(pop$pop_moe >= 0))
bg$tract_id <- substr(bg$GEOID, 1, 11)
bg$population <- pop$population[match(bg$GEOID, pop$id)]
bg$pop_moe <- pop$pop_moe[match(bg$GEOID, pop$id)]
tenure <- "labs/lab02/starter/data/tenure.csv"
stopifnot(setequal(bg$tract_id, read.csv(tenure, colClasses = "character")$GEOID))
file.copy(tenure, file.path(out, "tenure.csv"))
city <- st_sf(place = "Baltimore City", geometry = st_union(st_geometry(bg)))
st_write(bg, file.path(out, "zones.gpkg"), layer = "groups", quiet = TRUE)
st_write(city, file.path(out, "zones.gpkg"), layer = "city", quiet = TRUE)
imp <- paste0("https://www.mrlc.gov/geoserver/mrlc_Fractional-Impervious-Surface-Native_conus_year_data/wcs?",
  "service=WCS&request=GetCoverage&version=1.0.0&coverage=mrlc_Fractional-Impervious-Surface-Native_conus_year_data:",
  "Fractional-Impervious-Surface-Native_conus_year_data&crs=EPSG:5070&bbox=1634685,1966185,1654785,1986885",
  "&width=670&height=690&format=GeoTIFF&time=2024-01-01T00:00:00.000Z")
get_file(imp, file.path(out, "impervious.tif"))
z <- rast(file.path(out, "impervious.tif"))
stopifnot(same.crs(z, "EPSG:5070"), all(dim(z) == c(690,670,1)),
          all(range(values(z), na.rm = TRUE) == c(0,100)))
message("Review snapshot here: ", out)
