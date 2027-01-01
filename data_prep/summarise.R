# Run from the Git repository root. Student projects do not depend on this script.
library(sf)
library(dplyr)
v <- "labs/vertical-city/starter"
p <- "labs/lab01/starter"
source(file.path(v, "R/windows.R"))
b <- st_read(file.path(v, "data/buildings.geojson"), quiet = TRUE) |> st_transform(26985)
stopifnot(nrow(b) == 2124L, !anyDuplicated(b$id), all(st_is_valid(b)))
windows <- make_windows(file.path(v, "data/centres.csv"))
b$window <- assign_window(b, windows)
b$reported <- !is.na(b$height_m) & b$height_m > 0
tab <- b |> st_drop_geometry() |> group_by(window) |>
  summarise(footprints = n(), with_height = sum(reported),
            floor_only = sum(!reported & !is.na(floors) & floors > 0))
stopifnot(sum(tab$with_height) == 111L)
print(tab)
print(table(b$window, b$height_src, useNA = "ifany"))
write.csv(tab, file.path(p, "data/windows.csv"), row.names = FALSE)
write.csv(st_drop_geometry(b)[c("id", "window", "height_m", "floors")],
          file.path(p, "data/footprints.csv"), row.names = FALSE, na = "")
# Makes small multiples with identical scale and north up. No clipping at box edges.
plot_windows <- function(file, highlight = TRUE, w = 2520, h = 960) {
  png(file, width = w, height = h, res = 180, type = "cairo", bg = "white")
  par(mfrow = c(1,3), mar = c(0,0,0,0), xaxs="i", yaxs="i")
  for (z in windows$window) {
    sub <- b[b$window == z,]
    mid <- st_coordinates(st_centroid(st_geometry(windows[windows$window==z,])))
    plot(NA, xlim = mid[1] + c(-395,395), ylim = mid[2] + c(-395,395),
         asp = 1, axes = FALSE, ann = FALSE)
    plot(st_geometry(sub), col=ifelse(sub$reported & highlight, "#00655C", "#C3CBCF"),
         border="white", lwd=.6, add=TRUE)
    plot(st_geometry(windows[windows$window==z,]), add=TRUE, lwd=1.6, lty=3, border="#4D5C61")
  }
  dev.off()
}
dir.create("assets", showWarnings=FALSE)
plot_windows("assets/windows.png")
