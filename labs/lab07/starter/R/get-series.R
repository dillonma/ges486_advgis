# Run from Heat.Rproj. Rebuild the entire verified series, or use the intact archive.
source("R/acquire.R")
series_files <- c(jul16="data/scene.tif", aug01="data/scene-0801.tif", aug25="data/scene-0825.tif")
series_ids <- c("LC09_L2SP_015033_20240716_02_T1","LC09_L2SP_015033_20240801_02_T1",
                "LC08_L2SP_015033_20240825_02_T1")
for (k in seq_along(series_files)) {
  f <- series_files[[k]]
  meta <- jsonlite::read_json(sub("tif$", "json", f))
  stopifnot(meta$id == series_ids[k], unname(tools::md5sum(f)) == meta$md5)
}
get_series <- function(fetch = TRUE) {
  if (!fetch) return(series_files)
  tryCatch({
    items <- find_scenes()
    got <- vapply(seq_along(series_ids), function(j) {
      f <- refresh_scene(items, series_ids[j])
      if (!identical(terra::values(open_scene(f)),terra::values(open_scene(series_files[j]))))
        stop("Different pixels for ",series_ids[j],". Keep the candidate for review.")
      f
    }, character(1))
    setNames(got,names(series_files))
  },error=function(e) {
    message("Series not replaced: ",conditionMessage(e)," Using all three archived scenes.")
    series_files
  })
}
