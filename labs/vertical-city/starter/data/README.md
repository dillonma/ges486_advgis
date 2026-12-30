# Baltimore building sample

Overture Maps Foundation, buildings release **2026-12-16.0**, retrieved 2026-12-30. © OpenStreetMap contributors, Overture Maps Foundation. Includes Microsoft Global ML Building Footprints. Distributed under the [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/). See [attribution](https://docs.overturemaps.org/attribution/), [schema](https://docs.overturemaps.org/schema/reference/buildings/building/) and [release catalog](https://stac.overturemaps.org/2026-12-16.0/collections.parquet).

`buildings.geojson` is a teaching extract, not a census of occupied buildings. One row per Overture building ID, excluding records marked underground. Coordinates are longitude and latitude in WGS84. A surface point calculated in EPSG:26985 selects each footprint inside one of three 600 m squares around the points in `centres.csv`. The squares are not neighborhood boundaries. Whole polygons can extend outside. No addresses, resident names or ownership data are provided.

- `height_m`: supplied height in metres. It may be modelled. Missing is not zero.
- `floors`: supplied number of above-ground floors. No automatic conversion.
- `footprint_src`: provider of the base record. `height_src`: provider of a height override, otherwise the base provider for a supplied height. Provider alone does not establish accuracy.
- `subtype`: broad use, often absent. `has_parts`: the parent may have more detailed parts. This file does not contain those parts. A simple extrusion cannot describe that roofline.
- Use the course copy for comparable results. The upstream release rotates. The course repository includes `data_prep/extract.py` and `data_prep/summarise.R` for auditing the selection rule.
