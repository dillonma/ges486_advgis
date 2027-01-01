# Run from VerticalCity.Rproj after the optional download. Never edit data/.
prepare_buildings <- function(path="input/baltimore.geojson") {
  source("R/windows.R",local=TRUE)
  if (!file.exists(path)) stop("Missing candidate file. Use the archive or finish the download.")
  b <- sf::st_read(path, quiet=TRUE)
  cols <- c("id","height","num_floors","sources","is_underground","subtype","has_parts")
  stopifnot(all(cols %in% names(b)), nrow(b)==43203, !anyDuplicated(b$id),
            !anyNA(b$id), sf::st_crs(b)==sf::st_crs(4326))
  b <- b[!b$is_underground | is.na(b$is_underground),cols]
  b <- sf::st_transform(b,26985)
  squares <- make_windows()
  hits <- sf::st_within(sf::st_point_on_surface(sf::st_geometry(b)),squares)
  stopifnot(all(lengths(hits)<=1))
  b <- b[lengths(hits)==1,]
  stopifnot(nrow(b)==2124,all(sf::st_is_valid(b)),!any(sf::st_is_empty(b)))
  provider <- function(s) {
    x <- jsonlite::fromJSON(s)
    base <- x$dataset[match("",x$property)]
    if (is.na(base)) base <- "Unspecified"
    h <- x$dataset[match("/properties/height",x$property)]
    c(base,if (is.na(h)) base else h)
  }
  src <- vapply(b$sources,provider,character(2))
  b$footprint_src <- src[1,]
  b$height_src <- ifelse(!is.na(b$height) & b$height>0,src[2,],NA_character_)
  b$height_m <- b$height
  b$floors <- b$num_floors
  ref <- sf::st_read("data/buildings.geojson",quiet=TRUE) |> sf::st_transform(26985)
  idx <- match(ref$id,b$id)
  stopifnot(!anyNA(idx), !anyDuplicated(idx))
  b <- b[idx,names(sf::st_drop_geometry(ref))]
  stopifnot(identical(assign_window(b,squares),assign_window(ref,squares)),
            all(vapply(names(sf::st_drop_geometry(ref)), function(k)
              isTRUE(all.equal(b[[k]],ref[[k]],check.attributes=FALSE)),logical(1))),
            all(abs(as.numeric(sf::st_area(b)-sf::st_area(ref)))<0.01))
  print(table(assign_window(b,squares),supplied=!is.na(b$height_m) & b$height_m>0))
  dir.create("input",showWarnings=FALSE)
  sf::st_write(b,"input/checked.gpkg",layer="buildings",append=FALSE,quiet=TRUE)
  message("Matched the class snapshot. Use input/checked.gpkg and record the release and date.")
}
