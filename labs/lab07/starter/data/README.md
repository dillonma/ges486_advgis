# Heat | Baltimore City

Open Heat.Rproj in RStudio Desktop. All files are local. Keep data unchanged; write to output. The public course [preparation script](https://github.com/dillonma/ges486_advgis/blob/main/data_prep/heat.R) stages a new snapshot separately. The July scene was retrieved December 31, 2026, and the two August scenes on January 1, 2027. See the individual JSON manifests for exact UTC retrieval and acquisition times.

## Lab 7

- [Landsat 9 Collection 2 Level 2, July 16, 2024](https://planetarycomputer.microsoft.com/api/stac/v1/collections/landsat-c2-l2/items/LC09_L2SP_015033_20240716_02_T1), USGS via Microsoft Planetary Computer. The 560-column, 690-row crop is on the source 30 m grid in WGS 84 / UTM 18N (EPSG:32618). The ST_B10 thermal measurement has coarser native support. This is not an air temperature record.
- `scene.json` records the time in UTC, item, requests, scale factors, offsets and file checksum. `candidates.csv` ranks eligible path 015 row 033 Tier 1 L2SP scenes in June through August 2024 by full-scene cloud percentage. Use the pinned item, never an unrecorded substitution.
- `scene.tif` is a four-band GeoTIFF of unscaled integers. In order: thermal_dn (lwir11, ST_B10), red_dn (red, SR_B4), nir_dn (nir08, SR_B5), qa_pixel (QA_PIXEL). Zero is fill in science bands. Apply [USGS scale and offset](https://www.usgs.gov/faqs/how-do-i-use-a-scale-factor-landsat-level-2-science-products) once, not to flags. Temperature valid DN: 293 through 65535. Surface reflectance valid DN: 7273 through 43636. Use finite denominators and nonnegative reflectance.
- `R/flags.R` tests any specified [QA_PIXEL bits](https://www.usgs.gov/landsat-missions/landsat-collection-2-quality-assessment-bands) starting from bit 0: fill, dilated cloud, cirrus, cloud, shadow, snow. Bit 7 marks water. The class rule screens those six flags, then excludes water for a land comparison. No aerosol or radiometric saturation band is included. A retained pixel is not a guarantee of quality.
- `restart.tif` is a recovery input for Lab 8 only. It contains screened Celsius and NDVI for city cell centers, no water, natural range reflectance and positive NDVI denominator. State if you use it. Do not submit it as your own Lab 7 result.

### Three-date series

The companion extracts are [Landsat 9, August 1](https://planetarycomputer.microsoft.com/api/stac/v1/collections/landsat-c2-l2/items/LC09_L2SP_015033_20240801_02_T1) and [Landsat 8, August 25](https://planetarycomputer.microsoft.com/api/stac/v1/collections/landsat-c2-l2/items/LC08_L2SP_015033_20240825_02_T1), 2024, path 015 row 033. Files scene-0801 and scene-0825 use the same grid, four-band order and screening conventions as July. Each .json records its own metadata, request and checksum. This is a fixed comparison, not a representative sample of summer.

In the RStudio Console, run `source("R/get-series.R")` then `paths <- get_series()`. Only three exact matches are accepted. Inspect paths before reporting a successful retrieval. `get_series(FALSE)` reads the verified local archive. The original single-date get-scene.R remains available for July alone. The offline render must not depend on a network request.

## Lab 8

- `restart-series.tif`: recovery only, three Celsius layers (jul16, aug01, aug25). All use the intersection of valid land temperature and NDVI across all three dates. Do not substitute this restricted July layer for the single-date baseline in the regression.

- `impervious.tif`: 2024 [USGS Annual NLCD fractional impervious surface](https://www.usgs.gov/centers/eros/science/annual-nlcd-fractional-impervious-surface) via [MRLC WCS](https://www.mrlc.gov/data-services-page), 0–100 percent, native 30 m Albers grid (EPSG:5070). It includes constructed surfaces, not tenure or ownership. Reproject to the temperature template before stacking.
- `zones.gpkg`: [Census 2024 TIGER/Line block groups](https://www2.census.gov/geo/tiger/TIGER2024/BG/tl_2024_24_bg.zip), Maryland, county-equivalent 510, projected to EPSG:32618. Layer groups contains 618 polygons. Layer city dissolves them, including water. GEOID is 12-character text. tract_id is its first 11 characters.
- `population` and `pop_moe`: [2020–2024 ACS five-year B01003](https://data.census.gov/table/ACSDT5Y2024.B01003), estimate and 90% margin for total residents (B01003_001E and M). We use point estimates as weights, not as exact counts. No uncertainty is propagated through that calculation.
- `tenure.csv`: Lab 2 [ACS B25003](https://data.census.gov/table/ACSDT5Y2024.B25003?q=B25003), 199 tracts. Read GEOID and tract as text. Occupied, owner and renter refer to housing units, with 90% count margins of error in the _moe columns. A missing rate is not zero. The universe excludes vacant homes and group quarters.

Dates and measurement units differ. One daytime overpass cannot measure indoor conditions, heat over a summer, cooling costs or the availability of a break at work.
