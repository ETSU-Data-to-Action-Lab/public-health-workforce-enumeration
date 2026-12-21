# U.S. Public Health Workforce Dashboard

An interactive R/Quarto dashboard for exploring the size, geographic distribution, occupational composition and characteristics of the U.S. governmental public health workforce.

The dashboard uses published aggregate estimates from [*An Enumeration of the Public Health Workforce in 2024*](https://cworph.umn.edu/sites/cworph.umn.edu/files/2024-08/enumeration-2024.pdf) (Leider et al., 2024). The project provides a reproducible workflow for preparing, validating and visualizing workforce data.

## Dashboard contents

| Section | Description |
|---|---|
| Overview | National workforce estimates, state and local workforce composition, occupational groups and workforce characteristics |
| Trends | Historical workforce estimates and changes in source-data completeness |
| Geography | HHS regional map, rankings, workforce profiles and confidence intervals |
| Occupations | Interactive profiles and comparisons across 18 occupational groups |
| Retention | Intentions to leave or retire, workforce tenure and related characteristics |
| Data & methods | Source documentation, definitions, limitations and downloadable datasets |

## Requirements and rendering

The project requires R and the Quarto CLI. RStudio is the recommended development environment.

### R environment

The project uses `renv` to manage R package dependencies in an isolated project library. The `renv.lock` file records the R version and package versions used by the project.

Open the RStudio project and restore the recorded package environment:

```r
renv::restore()
```

This installs the required R packages, including those used for data preparation, visualization and rendering. The project activation script normally bootstraps `renv` when the project is opened for the first time.

R, Quarto and any required system libraries must be installed separately; `renv` manages R packages, not these external dependencies.

### Rendering

Open `index.qmd` and select **Render**. Data preparation and validation run automatically during rendering.

Alternatively, from the project root in the R console:

```r
quarto::quarto_render(as_job = FALSE)
```

The output is `_site/index.html`. The project is configured to embed resources in a standalone HTML document, including the interactive charts and downloadable data.

## Project structure

```text
.
├── .Rprofile                   # Activates the project R environment
├── _quarto.yml                 # Quarto rendering and output configuration
├── index.qmd                   # Shared setup, navigation and section includes
├── styles.css                  # Dashboard styling
├── README.md
├── workforce-quarto-modular.Rproj
├── renv.lock                   # Recorded R package dependencies and versions
├── renv/                       # Environment activation and settings
│   ├── activate.R
│   ├── settings.json
│   └── .gitignore
├── sections/                   # Dashboard content, organized by tab
│   ├── _overview.qmd
│   ├── _trends.qmd
│   ├── _geography.qmd
│   ├── _occupations.qmd
│   ├── _retention.qmd
│   └── _methods.qmd
├── code/
│   ├── prepare_data.R          # Import, transformation and derived estimates
│   ├── validate_data.R         # Data integrity and consistency checks
│   └── presentation.R          # Shared R plotting and display functions
└── data/
    ├── national.csv
    ├── completeness.csv
    ├── regions.csv
    ├── occupations.csv
    ├── state_tiles.csv
    └── dictionary.md
```

Each dashboard tab has its own Quarto document containing its layout, charts, controls and explanatory text. The sections are assembled through Quarto's include functionality in `index.qmd` and share a common execution context. Render `index.qmd`, rather than individual section files.

## Analytical and publishing workflow

```text
Published aggregate data (CSV)
             ↓
    R data preparation
    and validation
             ↓
 Chart-ready analytical data
             ↓
    Quarto + ggplot2 +
    Observable Plot / Inputs
             ↓
   Interactive HTML dashboard
```

- **R** handles data import, validation, derived measures, rankings and preparation of chart-ready datasets.
- **Quarto** provides document structure, navigation, layout, source notes and publication.
- **ggplot2** generates static charts. R also generates summary indicators and tables.
- **Observable JS and Observable Plot** provide browser-side filtering and interactive visualizations using aggregate data passed from R through `ojs_define()`.
- **CSS** defines the color palette, typography and responsive panel styling.

All substantive estimates and derived measures are prepared in R. Browser-side code selects and displays the prepared data.

## Data sources

| File | Contents | Reference |
|---|---|---|
| `national.csv` | National workforce estimates and published confidence intervals | Page 21; Table 5 |
| `completeness.csv` | NACCHO data completeness by measure and year | Table 2 |
| `regions.csv` | Regional workforce counts, rates and confidence intervals | Tables 3 and 6 |
| `occupations.csv` | Occupational FTEs, demographics, education, tenure and retention intentions | Tables 7–13 |
| `state_tiles.csv` | Schematic coordinates for the regional tile map | Layout data only |

See [the data dictionary](data/dictionary.md) for variable definitions, units, reference years and source locations.

## Updating the dashboard

For new comparable national estimates or data completeness observations:

1. Append the new observations to `data/national.csv` or `data/completeness.csv`, retaining historical observations and their reference years.
2. Include available confidence bounds and source references.
3. Render `index.qmd`. Historical charts, latest available estimates, change calculations and data downloads are regenerated from the input files.
4. Review validation warnings, verify estimates against the source and check the rendered dashboard before publication.

Regional and occupational datasets currently represent single-period snapshots. When updating these datasets, review the corresponding `region_year`, `fte_year` and `survey_year` settings in `code/prepare_data.R`, together with affected source notes. Adding regional or occupational trends requires a reference-year dimension and harmonization across releases.

Routine updates with consistent data definitions and structures do not require changes to the historical chart code. Changes in source structure, classification or methodology may require changes to data preparation and validation.

## Maintaining the project

| Task | Location |
|---|---|
| Modify a tab's charts, controls or layout | Corresponding file in `sections/` |
| Modify shared interactive chart functions | `index.qmd` |
| Modify data processing or derived estimates | `code/prepare_data.R` |
| Modify validation rules | `code/validate_data.R` |
| Modify shared R plotting and display functions | `code/presentation.R` |
| Change colors, fonts or panel styling | `styles.css` |
| Change rendering options | `_quarto.yml` |
| Manage R package dependencies | `renv.lock` (via `renv`) |

### Maintaining R package dependencies

After adding or updating R packages, confirm that the dashboard renders successfully and record the updated environment:

```r
renv::snapshot()
renv::status()
```

Ensure that packages used indirectly through the rendering configuration (such as `svglite`) and the optional R-console rendering command (`quarto`) are included in the lockfile.

Track `renv.lock`, `.Rprofile` and the `renv` activation and settings files in version control. The local package library is excluded from version control.

## Scope and limitations

The dashboard starts from published aggregate estimates rather than original survey or administrative datasets. It does not reproduce the report's underlying statistical estimation and imputation procedures. Input validation checks data consistency but does not independently establish the accuracy or cross-year comparability of the published estimates.

Workforce headcounts and full-time equivalents are distinct measures. Staffing estimates and workforce characteristics have different reference years. Regional map tiles represent HHS regional estimates, not individual state estimates. Historical charts describe changes in repeated cross-sectional estimates, not individual workforce trajectories.

## Technical documentation

- [Quarto HTML documents](https://quarto.org/docs/output-formats/html-basics.html)
- [Quarto includes](https://quarto.org/docs/authoring/includes.html)
- [Quarto and Observable JS](https://quarto.org/docs/computations/ojs.html)
- [ggplot2](https://ggplot2.tidyverse.org/)
- [Observable Plot](https://observablehq.com/plot/)
- [renv](https://rstudio.github.io/renv/)
