# Optional network step. Run in the RStudio Console with source("R/get-scene.R").
# The classroom render never requires the network or reads an unverified download.
source("R/acquire.R")
scene_file <- tryCatch({
  items <- find_scenes()
  print(scene_table(items))
  refresh_scene(items)
}, error = function(e) {
  message("Live acquisition did not complete: ", conditionMessage(e))
  message("Using the bundled July 16 scene. No new data were substituted.")
  "data/scene.tif"
})
scene <- open_scene(scene_file)
message("Active input: ", scene_file)
