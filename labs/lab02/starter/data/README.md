# Baltimore City tenure by census tract

Each row of `tenure.csv` is a Baltimore City census tract. Source: U.S. Census Bureau, [2020–2024 American Community Survey five-year estimates, B25003, Tenure](https://data.census.gov/table/ACSDT5Y2024.B25003?q=B25003). The universe is **occupied housing units**. This is one period estimate, not five annual observations. Downloaded December 30, 2026.

| Course column | Census field | Meaning |
|:--|:--|:--|
| GEOID | GEO_ID without 1400000US | Text join key: 24 for Maryland, 510 for Baltimore City, six tract digits |
| tract | Derived from GEOID | Display label, not a national join key. Preserve as text. |
| occupied, occupied_moe | B25003_001E, B25003_001M | All occupied housing units and 90% margin of error |
| owner, owner_moe | B25003_002E, B25003_002M | Owner-occupied units and 90% margin of error |
| renter, renter_moe | B25003_003E, B25003_003M | Renter-occupied units and 90% margin of error |

The [Census API dictionary](https://api.census.gov/data/2024/acs/acs5/groups/B25003.html) puts E or M last. The [summary file](https://www2.census.gov/programs-surveys/acs/summary_file/2024/table-based-SF/data/5YRData/acsdt5y2024-b25003.dat) puts it before the number. The [course extraction script](https://github.com/dillonma/ges486_advgis/blob/main/data_prep/tenure.R) selects tract rows starting with `1400000US24510`, checks the columns and keeps zeros. No geometry or names of people are included.

See [ACS subject definitions, Tenure](https://www2.census.gov/programs-surveys/acs/tech_docs/subject_definitions/2024_ACSSubjectDefinitions.pdf). Renter occupancy includes occupancy without payment of rent. Vacant housing and group quarters are outside this universe. A published count margin is in units, not percentage points. See [Census guidance on margins of error](https://www.census.gov/content/dam/Census/programs-surveys/acs/guidance/training-presentations/2016_MOE_Slides_01.pdf).
