# Walmart Demand Forecasting

This repository turns my `ECON 491 Data Analytics` course project into a portfolio-ready case study on Walmart demand forecasting. The project uses the M5-style Walmart sales data to study how demand changes across California, Texas, and Wisconsin and compares several forecasting approaches, including OLS, lasso, and classical time-series models.

## Project Highlights

- Aggregates item-level Walmart sales into state-level daily demand series.
- Merges sales, calendar, and price data into a modeling-ready panel.
- Explores demand seasonality with interactive visualizations.
- Benchmarks OLS, lasso, AR, MA, and ARMA models on a 28-day holdout window.
- Preserves original class deliverables while adding a cleaner repository structure.

## Repository Structure

```text
analysis/   R Markdown analysis for the portfolio version
data/
  raw/      small raw files kept in repo
  sample/   lightweight samples of large source files for schema inspection
reports/    original class report, presentation, and model write-up
src/        reusable data prep helpers
```

## Data

The original project used large CSVs that are not practical for a standard public GitHub repository:

- `sales_train_validation.csv`
- `sales_test_validation.csv`
- `sell_prices.csv`
- `weights_validation.csv`

Those files are intentionally excluded here because they exceed normal GitHub-friendly repository size. This repo includes:

- `data/raw/calendar.csv`
- sampled versions of the large files under `data/sample/`

To fully reproduce the analysis, place the full source files above into `data/raw/`.

## How To Reproduce

1. Install the required R packages: `tidyverse`, `plotly`, `glmnet`, and `readr`.
2. Add the full Walmart source CSVs to `data/raw/`.
3. Open `analysis/walmart_forecasting.Rmd` in RStudio and knit the document.

## Included Deliverables

- [Final report](./reports/final-report.html)
- [Final presentation (HTML)](./reports/final-presentation.html)
- [Final presentation (PDF)](./reports/final-presentation.pdf)
- [Simple / naive / OLS model write-up](./reports/simple-naive-ols-model.html)

## Notes

This repository is adapted from coursework originally developed in `Econ 491 Data Analytics` and `Econ_491_DA`. I kept the original analytical direction, then reorganized the code and assets into a cleaner public-facing project structure.
