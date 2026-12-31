# Run from Heat.Rproj. No key, credentials, Python or GDAL command line needed.
# source("R/acquire.R"); refresh_scene()       # search and download the pinned scene
# source("R/acquire.R"); scene <- open_scene() # offline by default
heat_id <- "LC09_L2SP_015033_20240716_02_T1"
heat_bands <- c("lwir11", "red", "nir08", "qa_pixel")
heat_names <- c("thermal_dn", "red_dn", "nir_dn", "qa_pixel")
heat_extent <- c(351915, 368715, 4339215, 4359915) # xmin, xmax, ymin, ymax
heat_search <- paste0(
  "https://planetarycomputer.microsoft.com/api/stac/v1/search?",
  "collections=landsat-c2-l2&bbox=-76.72,39.19,-76.52,39.38",
  "&datetime=2024-06-01T00:00:00Z/2024-08-31T23:59:59Z&limit=60"
)

get_file <- function(url, target) {
  # Try once more on a transient network failure. Never edit data/ here.
  old <- options(timeout = max(60, getOption("timeout")))
  on.exit(options(old))
  for (attempt in 1:2) {
    status <- try(suppressWarnings(utils::download.file(
      url, target, mode = "wb", method = "libcurl", quiet = TRUE)), silent = TRUE)
    if (isTRUE(status == 0L) && file.exists(target) && file.size(target) > 0)
      return(invisible(target))
  }
  stop("Could not fetch the public data. Continue with open_scene().")
}

find_scenes <- function() {
  p <- tempfile(fileext = ".json")
  on.exit(unlink(p))
  get_file(heat_search, p)
  items <- jsonlite::read_json(p, simplifyVector = FALSE)$features
  usable <- function(x) {
    bbox <- unlist(x$bbox)
    grepl("^LC0[89]_L2SP_015033_[0-9]{8}_02_T1$", x$id) &&
      all(heat_bands %in% names(x$assets)) &&
      is.numeric(x$properties[["eo:cloud_cover"]]) &&
      x$properties[["eo:cloud_cover"]] >= 0 &&
      all(bbox[1:2] <= c(-76.72, 39.19)) && all(bbox[3:4] >= c(-76.52, 39.38))
  }
  items <- Filter(usable, items)
  if (!length(items)) stop("No eligible scenes. Continue with open_scene().")
  clouds <- vapply(items, function(x) x$properties[["eo:cloud_cover"]], numeric(1))
  ids <- vapply(items, function(x) x$id, character(1))
  items[order(clouds, ids)]
}

scene_table <- function(items) {
  do.call(rbind, lapply(items, function(x)
    data.frame(id = x$id, acquired_utc = x$properties$datetime,
               cloud_pct = x$properties[["eo:cloud_cover"]])))
}

read_grid <- function(file) {
  if (!file.exists(file)) stop("No scene file. Open the extracted Heat project.")
  x <- terra::rast(file)
  if (!(terra::nlyr(x) %in% c(4L, 5L)) ||
      !terra::same.crs(x, "EPSG:32618") ||
      !all(dim(x)[1:2] == c(690L, 560L)) ||
      !all(abs(as.vector(terra::ext(x)) - heat_extent) < 0.01) ||
      !all(abs(terra::res(x) - 30) < 1e-6))
    stop("Unexpected grid. Do not compare or stack these rasters.")
  # The service may append a rendering alpha channel. Use QA_PIXEL instead.
  x <- x[[1:4]]
  names(x) <- heat_names
  stopifnot(all(terra::scoff(x)[, 1] == 1), all(terra::scoff(x)[, 2] == 0))
  x
}

open_scene <- function(file = "data/scene.tif") read_grid(file)

refresh_scene <- function(items = find_scenes(), id = heat_id, dest = "output/acquired") {
  # Selection is auditable. Never silently replace the teaching scene with the latest.
  tab <- scene_table(items)
  i <- match(id, tab$id)
  if (is.na(i)) stop("Requested item not found. Continue with open_scene().")
  item <- items[[i]]
  stopifnot(grepl("^LC0[89]_L2SP_015033_[0-9]{8}_02_T1$", id),
            item$properties[["proj:epsg"]] == 32618)
  transform <- unlist(item$properties[["proj:transform"]])
  stopifnot(all(transform[c(1, 2, 4, 5)] == c(30, 0, 0, -30)),
            (heat_extent[1] - transform[3]) %% 30 == 0,
            (heat_extent[4] - transform[6]) %% 30 == 0)
  bands <- lapply(item$assets[heat_bands], function(a) a[["raster:bands"]][[1]])
  stopifnot(bands$lwir11$scale == 0.00341802, bands$lwir11$offset == 149,
            bands$red$scale == 0.0000275, bands$nir08$scale == 0.0000275,
            bands$red$offset == -0.2, bands$nir08$offset == -0.2)
  # Ask for the four native 30 m grids by STAC key, not display tiles or a PNG.
  url <- paste0("https://planetarycomputer.microsoft.com/api/data/v1/item/bbox/",
    paste(heat_extent[c(1, 3, 2, 4)], collapse = ","), "/560x690.tif?",
    "collection=landsat-c2-l2&item=", id, "&assets=",
    paste(heat_bands, collapse = "&assets="),
    "&coord_crs=EPSG:32618&dst_crs=EPSG:32618")
  tmp <- tempfile(fileext = ".tif")
  on.exit(unlink(tmp))
  get_file(url, tmp)
  x <- read_grid(tmp)
  # Read every pixel before writing. Reject empty bands or an HTML error response.
  val <- terra::values(x)
  stopifnot(ncol(val) == 4, all(is.finite(val)), all(val >= 0),
            all(val <= 65535), all(colSums(val > 0) > 0))
  dir.create(dest, showWarnings = FALSE, recursive = TRUE)
  run <- tempfile(paste0(id, "-"), tmpdir = dest)
  if (!dir.create(run)) stop("Cannot create a new output directory.")
  out <- file.path(run, "scene.tif")
  terra::writeRaster(x, out, datatype = "INT2U", NAflag = 65535,
                     gdal = c("COMPRESS=DEFLATE", "PREDICTOR=2"))
  check <- read_grid(out)
  stopifnot(all(terra::values(check) == val))
  write.csv(tab, file.path(run, "candidates.csv"), row.names = FALSE)
  jsonlite::write_json(list(id = id, acquired_utc = item$properties$datetime,
    cloud_pct = tab$cloud_pct[i], search = heat_search, request = url,
    retrieved_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
    band_order = heat_bands, metadata = bands,
    md5 = unname(tools::md5sum(out))), file.path(run, "scene.json"),
    pretty = TRUE, auto_unbox = TRUE, digits = NA)
  message("Validated ", id, " in ", run)
  out
}
