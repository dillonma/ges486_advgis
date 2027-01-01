library(sf)
library(dplyr)
e <- read.csv("Network-stage/edges.csv") |> st_as_sf(wkt = "wkt", crs = 26985)
ids <- unique(c(e$start,e$end))
xy <- st_coordinates(e)
ends <- rbind(xy[!duplicated(xy[,"L1"]),1:2],xy[!duplicated(xy[,"L1"],fromLast=TRUE),1:2])
nodes <- data.frame(connector = ids, ends[match(ids,c(e$start,e$end)),]) |>
  st_as_sf(coords = c("X","Y"), crs = 26985)
edges <- e |> mutate(from=match(start,ids),to=match(end,ids)) |> select(from,to,kind,way)
g <- igraph::graph_from_edgelist(as.matrix(st_drop_geometry(edges)[1:2]), directed=FALSE)
cc <- igraph::components(g)
main <- nodes[cc$membership == which.max(cc$csize),]
# Hypothetical sites located on actual connectors; not advertised cooling centers.
marks <- data.frame(site=c("A","B","C"),lon=c(-76.619,-76.599,-76.608),
                    lat=c(39.295,39.289,39.305)) |>
  st_as_sf(coords=c("lon","lat"),crs=4326) |> st_transform(26985)
sites <- main[st_nearest_feature(marks, main),]
sites$site <- marks$site
bg <- st_read("labs/lab07/starter/data/zones.gpkg",layer="groups",quiet=TRUE) |> st_transform(26985)
st_geometry(bg) <- st_point_on_surface(st_geometry(bg))
lonlat <- st_coordinates(st_transform(bg,4326))
origins <- bg[between(lonlat[,1],-76.627,-76.59) & between(lonlat[,2],39.284,39.307) &
              bg$population > 0, c("GEOID","population","pop_moe")]
stopifnot(!anyDuplicated(sites$connector), nrow(origins)>10, all(st_is_valid(edges)))
for (nm in c("nodes","edges","origins","sites")) {
  print(c(nm,nrow(get(nm))))
  st_write(get(nm),"Network-stage/walk.gpkg",layer=nm,quiet=TRUE)
}
print(cc$no)
print(sum(origins$population))
