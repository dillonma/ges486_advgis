# Data provenance

## Baltimore City tenure, Lab 2

Run `Rscript data_prep/tenure.R` from the repository root to reproduce the CSV from the Census Bureau’s [2020–2024 ACS five-year B25003 summary file](https://www2.census.gov/programs-surveys/acs/summary_file/2024/table-based-SF/data/5YRData/acsdt5y2024-b25003.dat). The script also accepts a local file as its first argument. The December 30, 2026 source had SHA-256 `68e963e1ed60fcf6b0658579cefc6498b7a9eb780b9f3e87fd1b9775c4d4ac6c`. The [data dictionary](../labs/lab02/starter/data/README.md) documents the universe and field mapping.

Run `Rscript data_prep/tract-map.R` with sf and ggplot2 for the locator. This uses [2024 Maryland TIGER/Line tracts](https://www2.census.gov/geo/tiger/TIGER2024/TRACT/tl_2024_24_tract.zip), checks all 199 keys and labels against the table, projects to NAD83 / Maryland (EPSG:26985) and shows a north-up detail of two adjacent tracts. Their color denotes selection only. Neither script runs during a student render.

## Building footprints, Labs 1 and 6

This is a deliberately small, stable extract. No API key, external database or cloud access is needed for the assigned work. See the [data dictionary and license](../labs/vertical-city/starter/data/README.md).

1. Selection: the [December 2026 STAC index](https://stac.overturemaps.org/2026-12-16.0/collections.parquet) intersected the Baltimore window with one building shard, 00055. The extract script uses only that shard, then applies the projected interior-point rule. Tested with Python, DuckDB 2.0.1, Shapely 2.2.0 and pyproj 3.8.0. Run `python data_prep/extract.py path/to/shard.parquet` to recreate the extract. With no argument the script attempts a 713 MB download. The upstream files expire. Use the tracked GeoJSON afterwards.
2. Integrity: SHA-256 of `buildings.geojson` is `edcfe2d16965e06756f4f1b67f0c0e091c828d3fdd500f7fa8daa5abeb94f938`. The calculated values describe these windows and this release only.
3. Run `Rscript data_prep/summarise.R` at the repo root with sf and dplyr to rebuild the Lab 1 CSV and plan views from this archived GeoJSON. For a new release, rerun and check provider licenses, sample sizes, all teaching examples, figure labels and answer keys before revising the expected counts.
4. For a new place, use [overtureR](https://cran.r-project.org/web/packages/overtureR/readme/README.html) or [Overture Explorer](https://explore.overturemaps.org/). Record release, source fields, projection and query boundary. Do not silently substitute a current result for the frozen sample.
