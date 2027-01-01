# These checks are deliberately strict for the fixed Baltimore exercise.
# Only use this helper with the distributed data, not with your own project.
keys <- c(GEOID = "character", tract = "character")
use_table <- function(path = "input/tracts.csv") {
  reference <- read.csv("data/lab02.csv", colClasses = keys)
  if (!file.exists(path)) path <- "data/lab02.csv"
  cat("Table:", path, "\n")
  d <- read.csv(path, colClasses = keys)
  if (!all(names(reference) %in% names(d)) || nrow(d) != 199 ||
      anyDuplicated(d$GEOID) || !setequal(d$GEOID, reference$GEOID))
    stop("Expected the full Lab 2 table with 199 unique GEOIDs. Check the export, not the SQL or map labels.")
  ref <- reference[match(d$GEOID, reference$GEOID), ]
  if (!all(vapply(names(reference), function(nm)
      isTRUE(all.equal(d[[nm]], ref[[nm]], tolerance = 1e-8, check.attributes = FALSE)), logical(1))))
    stop("Counts, margins, labels or percentages differ from Lab 2. Keep full precision. Check input or rename it to use the recovery file.")
  d
}
use_map <- function() {
  path <- "output/housing.gpkg"
  if (!file.exists(path)) path <- "data/restart.gpkg"
  cat("Geometry:", path, "\n")
  x <- sf::st_read(path, layer = "housing", quiet = TRUE)
  ref <- read.csv("data/lab02.csv", colClasses = keys)
  if (!all(c("GEOID","tract","pct") %in% names(x)) || !is.character(x$GEOID) ||
      nrow(x) != 199L || anyDuplicated(x$GEOID) || !setequal(x$GEOID,ref$GEOID) ||
      !isTRUE(sf::st_crs(x)$epsg == 26985) || any(sf::st_is_empty(x)) ||
      !isTRUE(all(sf::st_is_valid(x)))) stop("Check Lab 4 keys, layer name and Maryland projection.")
  idx <- match(x$GEOID,ref$GEOID)
  if (!identical(x$tract,ref$tract[idx]) ||
      !isTRUE(all.equal(x$pct,ref$pct[idx],tolerance=1e-8)))
    stop("Match the unrounded percentage and text tract label to each GEOID.")
  x
}
