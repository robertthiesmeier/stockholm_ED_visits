# Emergency department visits in Stockholm by age group and sex, 2016-2035

Code to reproduce tables and figures.
The analysis uses aggregated, publicly available data. All input data are written into `ED_visits_Stockholm.Rmd`.

## Data

ED visits 2016-2025 by age group and sex: Socialstyrelsen, Statistikdatabasen, "Väntetider och besök vid sjukhusbundna akutmottagningar", Stockholm, all visits (extracted 2026-11-11).

Population by age group and sex, Stockholm county, 31 December: Statistics Sweden (SCB), Statistikdatabasen. Observed 2016-2025.

## Methods

Separate Poisson regression models for each age group, with log population as offset and a piecewise linear spline in calendar year (knots at 2019 and 2021). Robust (sandwich) standard errors. Models are fitted on 2016-2025 and projected to 2035 using projected population sizes. Confidence intervals for projected percentage changes use the delta method on the log-ratio of predicted counts. The observed 2022-2025 change uses the log-ratio of two independent Poisson counts. Sex-specific models use the same specification with the population of each sex as offset. Sensitivity analyses refit the models with no knots, one knot at 2020, and knots at 2020 and 2022.


## How to run

1. Open `ED_visits_Stockholm.Rmd` and set `fig_dir` in the `setup` chunk (line 24) to a folder on your computer.
2. Click Knit in RStudio, or run `rmarkdown::render("ED_visits_Stockholm.Rmd")`.

The PDF report (Tables 1-5, Figures 1-7) is written next to the .Rmd. The figures are also saved as 600 dpi PNG files in `fig_dir`:

| File | Content |
| --- | --- |
| fig1-rates-1.png | ED visit rates per 1,000 population by age group |
| fig2-counts-1.png | Number of ED visits by age group |
| fig3-counts-by-agegroup-1.png | Number of ED visits, one panel per age group |
| fig4-counts-by-sex-1.png | Number of ED visits by sex |
| fig5-sens-rates-1.png | Sensitivity analysis, rates |
| fig6-sens-women-1.png | Sensitivity analysis, women |
| fig7-sens-men-1.png | Sensitivity analysis, men |
