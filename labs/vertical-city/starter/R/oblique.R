# Optional CPU-only view. Draws simplified prisms, not architectural meshes.
# All coordinates are metres. The same camera and scale apply to all windows.
oblique <- function(b, place = "Downtown", field = "height_m", squares = make_windows()) {
  stopifnot(field %in% c("height_m", "scenario_m"), sf::st_crs(b)$epsg == 26985)
  x <- b[b$window == place, ]
  if (!nrow(x)) stop("Choose a window in the coverage table.")
  x <- suppressWarnings(sf::st_cast(x, "POLYGON"))
  xy <- sf::st_coordinates(sf::st_centroid(sf::st_geometry(x)))
  o <- sf::st_coordinates(sf::st_centroid(sf::st_geometry(squares[squares$window==place,])))
  theta <- pi * 0.18
  elev <- pi * 0.19
  rot <- matrix(c(cos(theta),-sin(theta),sin(theta),cos(theta)),2)
  turn <- function(xy) sweep(xy[,1:2,drop=FALSE], 2, o[1,], "-") %*% rot
  proj <- function(p, z = 0) cbind(p[,1], p[,2] * sin(elev) + z * cos(elev))
  rings <- lapply(sf::st_geometry(x), function(g) turn(g[[1]]))
  h <- x[[field]]
  old <- par(mar = c(0,0,0,0), xaxs = "i", yaxs = "i")
  on.exit(par(old))
  plot(NA, xlim=c(-470,470), ylim=c(-255,310), asp=1, axes=FALSE, ann=FALSE)
  for (g in rings) polygon(proj(g), col="#C6CFD1", border="white", lwd=.35)
  # Parallel light rays: visual cues only, not a sun/shadow study.
  for (i in which(is.finite(h))) {
    g <- rings[[i]]
    a <- proj(g)
    polygon(a[,1] + .43*h[i], a[,2] + .20*h[i], col="#263D4B24", border=NA)
  }
  for (i in order(turn(xy)[,2], decreasing=TRUE)) {
    if (!is.finite(h[i]) || h[i] <= 0) next
    g <- rings[[i]]
    A <- proj(g)
    B <- proj(g,h[i])
    warm <- !x$reported[i]
    cols <- if (warm) c("#965126","#C27633","#FFCA7F") else c("#104459","#11716E","#69C2B2")
    for (j in order(head(g[,2],-1) + tail(g[,2],-1), decreasing=TRUE)) {
      f <- rbind(A[j,], A[j+1,], B[j+1,], B[j,])
      shade <- if (diff(g[j:(j+1),1])*diff(g[j:(j+1),2])<0) 1 else 2
      polygon(f, col=cols[shade], border=cols[shade], lwd=.32)
    }
    polygon(B, col=cols[3], border="white", lwd=.44)
  }
}
