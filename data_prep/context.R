# Offline crosswalk for Lab 2. Reuse the archived block groups; no download.
library(sf)
library(dplyr)
bg <- st_read("labs/lab07/starter/data/zones.gpkg", layer="groups", quiet=TRUE)
d <- bg |> st_drop_geometry() |> group_by(GEOID=tract_id) |>
  summarise(groups=n(),residents=sum(population),.groups="drop") |> arrange(desc(GEOID))
stopifnot(nrow(d)==199, sum(d$groups)==618, !anyNA(d), sum(d$residents)==sum(bg$population))
write.csv(d,"labs/lab02/starter/data/context.csv",row.names=FALSE)
