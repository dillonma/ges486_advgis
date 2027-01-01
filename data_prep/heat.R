# Rscript data_prep/heat.R stages a new candidate, never replaces the class copy.
suppressPackageStartupMessages({library(sf); library(terra)})
source("labs/lab07/starter/R/acquire.R")
source("data_prep/geography.R")
stage <- tempfile("Heat-", tmpdir = getwd())
dir.create(stage)
src <- refresh_scene(dest = stage)
out <- dirname(src)
bg <- st_transform(baltimore("block group")[,c("GEOID","estimate","moe")],32618)
names(bg)[match(c("estimate","moe"),names(bg))] <- c("population","pop_moe")
stopifnot(nrow(bg)==618, all(bg$population>=0), all(bg$pop_moe>=0))
bg$tract_id <- substr(bg$GEOID, 1, 11)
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
