# Emergency department visits in Stockholm by age group and sex, 2016–2035

The analysis uses aggregated, publicly available data. All input data are included in `ED_visits_Stockholm.Rmd`.

## Data

- **ED visits, 2016–2025:** Socialstyrelsen statistics database, "Väntetider och besök vid sjukhusbundna akutmottagningar", Stockholm, all visits, by age group and sex (extracted 2026-11-11).
- **Population, 2016–2035:** Values from 2025 onwards are projections. Population by sex was not available.

## How to reproduce

1. Clone or download this repository.
2. Open `ED_visits_Stockholm.Rmd` in RStudio and click **Knit**, or run:

   ```r
   rmarkdown::render("ED_visits_Stockholm.Rmd")
   ```
