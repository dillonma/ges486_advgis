# Equal 600 m squares in NAD83 / Maryland. Centres are teaching choices.
# One point guaranteed inside each footprint assigns it to one window.
make_windows <- function(path = "data/centres.csv", side = 600) {
  centres <- read.csv(path) |>
    sf::st_as_sf(coords = c("lon", "lat"), crs = 4326) |>
    sf::st_transform(26985)
  xy <- sf::st_coordinates(centres)
  shapes <- lapply(seq_len(nrow(xy)), function(i) {
    ring <- matrix(c(-1,-1, 1,-1, 1,1, -1,1, -1,-1), ncol = 2, byrow = TRUE)
    sf::st_polygon(list(sweep(ring * side / 2, 2, xy[i, ], "+")))
  })
  sf::st_sf(window = centres$window, geometry = sf::st_sfc(shapes, crs = 26985))
}

assign_window <- function(footprints, windows) {
  pts <- sf::st_point_on_surface(sf::st_geometry(footprints))
  hits <- sf::st_within(pts, windows)
  stopifnot(all(lengths(hits) == 1L))
  windows$window[unlist(hits)]
}
