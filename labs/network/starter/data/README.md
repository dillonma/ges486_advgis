# Central Baltimore walking model

`walk.gpkg` uses NAD83 / Maryland, EPSG:26985, in metres. This is a **teaching model**, not a directions service or a list of open facilities. Do not plan a trip from it.

## Network

© OpenStreetMap contributors, Overture Maps Foundation, including TomTom contributions. [Overture Transportation](https://docs.overturemaps.org/schema/reference/transportation/segment/), release 2026-12-16.0, accessed January 1, 2027. See [attribution](https://docs.overturemaps.org/attribution/) and [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). The derived network is distributed under ODbL 1.0.

- `nodes`: one location per retained connector, keyed by `connector`. **Preserve row order**. Row numbers, not coordinate equality, identify endpoints in the edge table. Some crossings are grade-separated.
- `edges`: `from` and `to` are one-based indices into nodes. `way` identifies the source segment and `kind` its class. The baseline treats links as two-way. Only segments wholly within −76.638 to −76.580 longitude and 39.277 to 39.315 latitude were eligible. We split at recorded connector fractions along projected lines and align shared endpoint coordinates. Excluded clipped roads can break paths near the edge.
- This proxy uses footways, paths, pedestrian and living streets, steps, residential, tertiary, secondary and unclassified roads. We discard segments with non-allow rules applying generally or to foot travel. We do not model every turn, crossing, opening time, slope or wheelchair barrier. Sidewalk and street records can run in parallel. A graph island may reflect omissions or our filters.
- `sites`: three **hypothetical** cooling sites, A, B and C, placed at connectors in the largest component. Use their connector IDs to identify destinations, not the row numbers of this three-row layer.

## Population

`origins`: one interior point per included 2024 Baltimore City block group. Positive-population groups with their point inside −76.627 to −76.590, 39.284 to 39.307 enter the study. The smaller bounds reduce but cannot eliminate edge effects. `GEOID` is text. `population` and `pop_moe` are 2020–2024 ACS [B01003](https://data.census.gov/table/ACSDT5Y2024.B01003) point estimates and 90% margins from the course [Heat archive](https://dillonma.github.io/ges486_advgis/labs/lab08/). [2024 TIGER/Line geography](https://www.census.gov/geographies/mapping-files/time-series/geo/tiger-line-file.2024.html). New Census requests use tidycensus.

A point stands in for an entire block group. It is not a residence, weighted population center, observed pedestrian or location of a person needing assistance. Do not sum margins. Population totals in this exercise weight scenarios, not observed visits.

[Preparation scripts](https://github.com/dillonma/ges486_advgis/tree/main/data_prep) document the extraction.
