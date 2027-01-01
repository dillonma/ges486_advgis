# Read-only setup for both notebooks. Open Patterns.Rproj before sourcing.
library(sf)
library(spdep)
stopifnot(packageVersion("spdep") >= "1.3.5")
invisible(set.coresOption(1L))
dir.create("output", showWarnings = FALSE)
src <- if (file.exists("input/heat-tracts.csv")) "input/heat-tracts.csv" else "data/restart.csv"
d <- read.csv(src, colClasses = c(GEOID = "character", tract = "character"))
g <- st_read("data/tracts.gpkg", layer = "tracts", quiet = TRUE)
stopifnot(st_crs(g)$epsg == 4269, all(st_is_valid(g)), !any(st_is_empty(g)),
          nrow(g) == 199, nrow(d) == 199, !anyDuplicated(g$GEOID),
          !anyDuplicated(d$GEOID), all(grepl("^[0-9]{11}$", d$GEOID)),
          setequal(g$GEOID, d$GEOID),
          all(c("tract","area_c","coverage","ndvi","impervious") %in% names(d)),
          is.numeric(d$ndvi), all(is.finite(d$ndvi)), all(abs(d$ndvi)<=1),
          is.numeric(d$impervious), all(is.finite(d$impervious)),
          all(d$impervious>=0 & d$impervious<=100),
          is.numeric(d$area_c), all(is.finite(d$area_c)), sd(d$area_c) > 0,
          is.numeric(d$coverage), all(d$coverage > 0 & d$coverage <= 1))
g <- st_transform(g[order(g$GEOID), "GEOID"], 26985)
d <- d[match(g$GEOID, d$GEOID), ]
stopifnot(identical(d$GEOID, g$GEOID))
city <- st_sf(d[c("GEOID","tract","area_c","coverage")], geometry = st_geometry(g))
id <- city$GEOID
x <- setNames(city$area_c, id)
xy <- st_coordinates(st_point_on_surface(st_geometry(city)))
i <- which(id == "24510130400")
stopifnot(length(i) == 1, city$tract[i] == "1304")
cat(src, "|", length(id), "tracts |", sum(city$coverage < .5), "below half coverage\n")
