# Data provenance

All **new** Census requests go through [tidycensus](https://walker-data.com/tidycensus/reference/get_acs.html), including full-resolution geometry with `geometry=TRUE, cb=FALSE` in [geography.R](geography.R). Use a privately configured key outside the checkout. The class snapshots predate this migration. Their original source citations describe their lineage, not a second acquisition workflow. Builds and graded notebooks require no key.

## Baltimore heat, Labs 7 and 8

The [input dictionary](../labs/lab07/starter/data/README.md) contains units, IDs and source links. Students use `Heat.Rproj`, not the maintainer rebuild. From that project, `source("R/get-scene.R")` searches the [Planetary Computer catalog](https://planetarycomputer.microsoft.com/api/stac/v1/collections/landsat-c2-l2), sorts eligible scenes and retrieves the pinned July 16, 2024 item. The script keeps the local scene if the search, network or checks fail. See [acquire.R](../labs/lab07/starter/R/acquire.R) and the [request manifest](../labs/lab07/starter/data/scene.json).

From the repository root, run `Rscript data_prep/heat.R` to stage a **candidate** directory, never to replace class files in place. Requires sf, terra, jsonlite and tidycensus. The helper requests [2020–24 ACS B01003](https://data.census.gov/table/ACSDT5Y2024.B01003) with 2024 block-group geometry, checks the Lab 2 join and downloads [Annual NLCD through MRLC](https://www.mrlc.gov/data-services-page). Keep staging folders out of Git.

The Lab 8 recovery raster is produced separately by rendering a verified Lab 7 analysis on the selected inputs, not by the download script. Confirm the 30 m grid, original band names, outward crop and documented screening rules. Check it against a second implementation before copying the result as `restart.tif`. Review the screenshots, dates, candidate ranks and assignment checks before replacing any archived input. A site build never contacts the imagery services.

## Baltimore City tenure, Lab 2

Run `Rscript data_prep/tenure.R` from the root to stage B25003, B25064 and B19013 with 90% margins. Check the new tenure fields against the original December 2026 extract and inspect missing medians before promoting any files. Run `Rscript data_prep/context.R` to reconstruct the reverse-ordered population crosswalk from the frozen Heat block groups. See the [dictionary](../labs/lab02/starter/data/README.md).

Run `Rscript data_prep/tract-map.R` with sf and ggplot2 for the locator. This uses [2024 Maryland TIGER/Line tracts](https://www2.census.gov/geo/tiger/TIGER2024/TRACT/tl_2024_24_tract.zip), checks all 199 keys and labels against the table, projects to NAD83 / Maryland (EPSG:26985) and shows a north-up detail of two adjacent tracts. Their color denotes selection only. Neither script runs during a student render.

## Housing, Labs 3–5

Run `Rscript data_prep/housing.R` from the repository root with sf installed. The geometry helper requests the 2024 tract vintage with tidycensus. The script stages fresh files in a new Housing directory. Compare the unrounded Lab 2 export, all 199 keys, tract labels and geometry, the one undefined share and the three Lab 6 teaching centers before updating the [student inputs](../labs/lab03/starter/data/README.md). The recovery layer omits interval and class results. A build needs no network access.

## Building footprints, Labs 1 and 6

This is a deliberately small, stable extract. No API key, external database or cloud access is needed for the assigned work. See the [data dictionary and license](../labs/vertical-city/starter/data/README.md).

1. Selection: the [December 2026 STAC index](https://stac.overturemaps.org/2026-12-16.0/collections.parquet) intersected the Baltimore window with one building shard, 00055. The extract script uses only that shard, then applies the projected interior-point rule. Tested with Python, DuckDB 2.0.1, Shapely 2.2.0 and pyproj 3.8.0. Run `python data_prep/extract.py path/to/shard.parquet` to recreate the extract. With no argument the script attempts a 713 MB download. The upstream files expire. Use the tracked GeoJSON afterwards.
2. Integrity: SHA-256 of `buildings.geojson` is `edcfe2d16965e06756f4f1b67f0c0e091c828d3fdd500f7fa8daa5abeb94f938`. The calculated values describe these windows and this release only.
3. Run `Rscript data_prep/summarise.R` at the repo root with sf and dplyr to rebuild both Lab 1 CSVs and plan views from this archived GeoJSON. For a new release, rerun and check provider licenses, sample sizes, all teaching examples, figure labels and answer keys before revising the expected counts.
4. For a new place, use [overtureR](https://cran.r-project.org/web/packages/overtureR/readme/README.html) or [Overture Explorer](https://explore.overturemaps.org/). Record release, source fields, projection and query boundary. Do not silently substitute a current result for the frozen sample.

The [optional Lab 6 guide](../labs/vertical-city/acquire.qmd) uses the single pinned building partition. Do not run a global scan if the public catalog rotates. Filters and provider checks are in [prepare-buildings.R](../labs/vertical-city/starter/R/prepare-buildings.R).

## Walking model

Derived Overture Transportation network, ODbL 1.0. Credit and limitations are in the [Network dictionary](../labs/network/starter/data/README.md). Retrieve the two December 2026 partitions [26](https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com/release/2026-12-16.0/theme=transportation/type=segment/part-00026-d047ae68-e5e9-54f2-98e1-ef4559c8f51f-c000.zstd.parquet) and [27](https://overturemaps-us-west-2.s3.us-west-2.amazonaws.com/release/2026-12-16.0/theme=transportation/type=segment/part-00027-a257fc55-d7e4-5247-92fb-06789a6d83fc-c000.zstd.parquet) outside Git. With DuckDB, Shapely and pyproj run `python data_prep/network.py /path/to/26.parquet /path/to/27.parquet` and then `Rscript data_prep/network.R` with sf, dplyr and igraph. Compare Network-stage/walk.gpkg against the shipped file. Keep the original node order. Verify 18,946 nodes, 22,340 edges, 41 interior points, 3 hypothetical sites and 635 components. The classroom analysis uses sf and sfnetworks. No one needs to download the raw partitions to complete it.
