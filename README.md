# Emergency department visits in Stockholm by age group and sex, 2016–2035

Code to reproduce the analyses, tables and figures in:

> [Authors]. [Title]. [Journal, year]. [DOI]

The analysis uses aggregated, publicly available data. All input data are included in `ED_visits_Stockholm.Rmd`, so no separate data files are needed.

## Contents

| File | Description |
| --- | --- |
| `ED_visits_Stockholm.Rmd` | Input data, models, tables and figures. Renders to a PDF report. |
| `README.md` | This file. |

## Data

- **ED visits, 2016–2025:** Socialstyrelsen statistics database, "Väntetider och besök vid sjukhusbundna akutmottagningar", Stockholm, all visits, by age group and sex (extracted 2026-11-11). The youngest age band in the source is 19–34 years.
- **Population, 2016–2035:** [source]. Values from 2025 onwards are projections. Population by sex was not available.

## Methods in brief

- **Models:** separate Poisson regression models for each age group, with log population as the offset.
- **Trend:** a piecewise linear spline in calendar year, with knots at 2019 and 2021.
- **Standard errors:** robust (sandwich).
- **Estimation and projection:** models are fitted on 2016–2025 and projected to 2035 using projected population sizes.
- **Confidence intervals:**
  - Projected counts and rates: 95% CIs on the linear predictor scale, back-transformed.
  - Projected percentage changes: the delta method on the log-ratio of predicted counts.
  - Observed percentage change: the log-ratio of two independent Poisson counts.
- **Sex-specific models:** the same specification, using the total population of each age group as the offset. Results are reported as numbers of visits.
- **Sensitivity analysis:** alternative spline specifications: no knots, a single knot at 2020, and knots at 2020 and 2022.

## Requirements

- **R** (developed with R [x.x.x]).
- **R packages:** `rmarkdown`, `knitr`, `ggplot2` and `kableExtra`. Missing packages are installed automatically when you render.
- **A LaTeX distribution with XeLaTeX,** for the PDF. The easiest option is TinyTeX:

  ```r
  install.packages("tinytex")
  tinytex::install_tinytex()
  ```

## How to reproduce

1. Clone or download this repository.
2. Open `ED_visits_Stockholm.Rmd` in RStudio and click **Knit**, or run:

   ```r
   rmarkdown::render("ED_visits_Stockholm.Rmd")
   ```

### Output

- **`ED_visits_Stockholm.pdf`:** Tables 1–5 and Figures 1–7.
- **`figures/`:** all figures as 600 dpi PNG files, named by chunk:
  - `fig1-rates-1.png`: ED visit rates per 1,000 population by age group.
  - `fig2-counts-1.png`: number of ED visits by age group.
  - `fig3-counts-by-agegroup-1.png`: number of ED visits, one panel per age group.
  - `fig4-counts-by-sex-1.png`: number of ED visits by sex.
  - `fig5-sens-rates-1.png`: sensitivity analysis, rates.
  - `fig6-sens-women-1.png`: sensitivity analysis, women.
  - `fig7-sens-men-1.png`: sensitivity analysis, men.

To save the figures somewhere else, change `fig_dir` at the top of the `setup` chunk. To put the PDF in another folder, render from the console with `rmarkdown::render("ED_visits_Stockholm.Rmd", output_dir = "your/path")`.

## License

[License, e.g. MIT for the code]

## Contact

[Name, affiliation, email]
