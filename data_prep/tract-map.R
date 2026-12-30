# Optional: redraw the teaching locator with Rscript data_prep/tract-map.R [local.zip].
library(sf)
library(ggplot2)
args <- commandArgs(trailingOnly = TRUE)
if (length(args)) {
  src <- normalizePath(args[1])
} else {
  src <- tempfile(fileext = ".zip")
  download.file("https://www2.census.gov/geo/tiger/TIGER2024/TRACT/tl_2024_24_tract.zip",
                src, mode = "wb")
}
md <- st_read(paste0("/vsizip/", src), quiet = TRUE)
city <- st_transform(md[md$COUNTYFP == "510", ], 26985)
csv <- read.csv("labs/lab02/starter/data/tenure.csv", colClasses = c(GEOID = "character", tract = "character"))
stopifnot(!anyDuplicated(city$GEOID), setequal(city$GEOID, csv$GEOID),
          all(city$NAME == csv$tract[match(city$GEOID, csv$GEOID)]))
pair <- city[city$NAME %in% c("402", "2201"), ]
xy <- st_coordinates(st_point_on_surface(st_geometry(pair)))
labels <- data.frame(tract = pair$NAME, x = xy[,1], y = xy[,2])
labels$lx <- labels$x + ifelse(labels$tract == "402", -970, 1150)
labels$ly <- labels$y + ifelse(labels$tract == "402", 480, -510)
mid <- colMeans(xy)
m <- ggplot() +
  geom_sf(data = city, fill = "#EDF1F2", color = "#9AABAF", linewidth = .32) +
  geom_sf(data = pair, fill = "#006860", color = "#FFFFFF", linewidth = .75) +
  geom_segment(data = labels, aes(x = x, y = y, xend = lx, yend = ly), linewidth = .7, color = "#172E34") +
  geom_point(data = labels, aes(x, y), colour = "#FFFFFF", size = 2.7) +
  geom_label(data = labels, aes(lx, ly, label = paste("Tract", tract)), size = 7,
             fill = "white", fontface = "bold", label.padding = grid::unit(.32, "lines"),
             color = "#172E34", linewidth = 0) +
  coord_sf(xlim = mid[1] + c(-2400, 2400), ylim = mid[2] + c(-1650, 1650), expand = FALSE) +
  theme_void() + theme(plot.margin = margin(0, 0, 0, 0))
ggsave("assets/tenure-tracts.png", m, width = 8, height = 5.5, dpi = 200, bg = "white")
