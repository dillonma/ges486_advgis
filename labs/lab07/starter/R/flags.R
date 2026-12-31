# USGS Landsat 8/9 QA_PIXEL. TRUE means the flag is SET.
# https://www.usgs.gov/landsat-missions/landsat-collection-2-quality-assessment-bands
flag <- function(qa, bits) {
  stopifnot(all(bits %in% 0:15))
  mask_value <- as.integer(sum(2^unique(bits)))
  terra::app(qa, function(x) bitwAnd(as.integer(x), mask_value) != 0L)
}
