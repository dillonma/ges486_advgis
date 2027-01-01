# The vertical city

Open VerticalCity.Rproj, then vertical-city.qmd. Install sf, dplyr, knitr and rmarkdown once in your R console if needed. The starter only loads inputs. Design and test your own coverage, clipping, volume and export code following the [Lab 6 brief](https://dillonma.github.io/ges486_advgis/labs/vertical-city/). Render before opening output/city.gpkg in QGIS. Close the dataset before rendering again, especially on Windows. Save your QGIS project here with relative paths. Keep the entire folder.

The optional R oblique renderer uses a fixed parallel camera and exterior polygon rings. It omits courtyards, detailed rooflines and terrain. Faces are painted in an approximate depth order. Use it for comparison and accessibility, not for visibility or shadow modelling. The plan view and the coverage table are essential to interpretation. See data/README.md for the dataset and license.

[Optional acquisition guide](https://dillonma.github.io/ges486_advgis/labs/vertical-city/acquire.html). The default path is offline. For self-acquisition run the bounded downloader in the Terminal, then prepare_buildings() in the R Console. Change use_download only after the checks pass. Keep input/checked.gpkg for rendering. Never overwrite data/buildings.geojson.
