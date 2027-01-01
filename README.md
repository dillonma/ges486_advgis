# Advanced GIS | GES 486 and 687, UMBC

Students start an individual research poster in RStudio and Quarto in the first week. Analysis stays in a reproducible project. QGIS is the cartography studio: students refine a map, test what a second representation changes and decide which evidence belongs on the poster.

## Spring 2027

This is the reusable course base. [All ten labs](labs/index.qmd) have full instructions, portable projects, data and grading criteria. See the [syllabus](syllabus/index.qmd), [schedule](schedule/index.qmd), [readings](readings/index.qmd), [data and guides](resources/index.qmd) and [poster milestones](project/index.qmd).

- **Course site:** [GitHub Pages](https://dillonma.github.io/ges486_advgis/) serves `docs/` from `main`.
- **Classroom:** Use RStudio Desktop in Source mode for the live demonstrations. Each lecture starts with a short problem students try on their own computer before the walkthrough.
- **Positron (optional):** If you already use [Positron for Quarto](https://positron.posit.co/quarto), you can use it for independent work. We teach, demonstrate and troubleshoot in RStudio Desktop, Source mode. You do not need to install a second editor.
- **Instructor material:** keep solutions, keys and student work out of this public repository, including branches and commit history. Keep both lecture editions in the private teaching repository. The site build rejects presentations and links to them. None of the class projects require credentials.
- **Housing sequence:** extract [Housing](labs/lab03/starter/) once. Render lab03.qmd (self-paced), lab04.qmd and lab05.qmd in order. Test the full Lab 2 export in `input/tracts.csv` and independent restarts. R packages: dplyr, ggplot2 and, from Lab 4, sf.
- **Raster sequence:** open the same [Heat project](labs/lab07/starter/) both weeks. Use `source("R/get-series.R")` and `paths <- get_series()` once in the Console for the automated Landsat search and download. Both notebooks render offline. If you missed the first week, Lab 8 has single-date and common-mask recovery rasters.

- **Spatial analysis and print sequence:** open [Patterns](labs/lab09/starter/) once. Install sf, spdep (1.3-5 or later) and spatialreg. Lab 9 reads Heat/output/heat-tracts.csv after you copy it to input/. Lab 10 reads output/patterns.gpkg. Both have independent offline entry points.
- **Poster studio:** [closing guide](project/studio.qmd), [worksheet](labs/lab01/starter/studio.qmd) and [rubric](project/index.qmd). Check both the draft and final handoffs. Students never need to publish work online.

## Build and check

Install Python 3 and [Quarto](https://quarto.org/docs/get-started/). From the repository root:

```sh
python tools/build.py
python -m http.server 8000 --directory docs
```

Open [the local preview](http://localhost:8000/). The build creates the student ZIPs from the `starter/` folders, stages only course content, renders Quarto, checks pages, local links and copies, then replaces the generated `docs/`. Do not hand-edit generated HTML or archives. Commit source, downloads and rendered output together. See [the review checklist](FLOWS.md).

Labs 3–5 develop functions for uncertainty, spatial overlay and sensitivity. Starting in Lab 6, student notebooks provide inputs and checks, not complete procedures. Three Landsat dates feed a separate persistence analysis; the July table remains the fixed input for regression diagnostics. Lab 10 adds a companion graphic and export audit.

[Labs 1 and 2](labs/index.qmd) now use record-level building coverage, keyed Census joins and programming for an organizing decision. For fresh Census requests use tidycensus only; keep the offline reference inputs. The [optional Overture route](labs/vertical-city/acquire.qmd) and [full network bonus](labs/network/index.qmd) have separate checks. The latter adds up to three points without changing the ten required labs or poster.

Student projects are standalone. Extract each ZIP **outside** the course repository before testing. Render `lab01.qmd` and `poster.qmd` inside Portfolio, `lab02.qmd` inside Tenure and `vertical-city.qmd` inside VerticalCity. Close any open QGIS layers before rerunning the latter. The poster extension and its license are bundled. See [data preparation](data_prep/README.md) for the Overture and Census extracts.

Render `lab07.qmd` and `lab08.qmd` in Heat. Test once with no generated files and again with the previous week’s export. See the [raster input guide](labs/lab07/starter/data/README.md).

When adding a lab, register its page in `_quarto.yml`, add its starter to `packets` in `tools/build.py` if needed. Update the lab list, schedule, readings, assessment and poster milestone together. Add any new file types deliberately to the ZIP allowlist and test the extracted project.

## Branches and release

1. Develop reusable labs on `main`. Before teaching, confirm the final exam slot and check a lab computer.
2. Create a teaching branch from the current base when you need a term-specific copy, for example `git switch -c terms/2028-spring main`. Keep announcements and dates on that branch. Bring general fixes back to `main` as focused changes. Leave past terms at their last taught state.
3. Pages serves **one** branch and directory at a time. A new branch does not publish itself. Keep `main:/docs` as the publication source unless you intentionally choose a teaching branch. Verify the homepage and downloads after any switch. The course URL need not change.

### Each time you teach it

Update `_variables.yml` for dates and meeting details. Review `syllabus/_calendar.md` for every class, holiday and reading, and `syllabus/index.qmd` for the calendar link, deadlines, contact details, grading and policies. Check [UMBC’s syllabus language](https://ecr.umbc.edu/sample-title-ix-responsible-employee-syllabus-language/) and replace `syllabus/_campus.md` if it has changed. Review private teaching materials, lab submission dates, software screenshots and the poster rubric. Rebuild and test before publishing.
