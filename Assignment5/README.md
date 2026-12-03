# BDA400 Assignment 5 — Technical Analysis Using R

**Student:** Ahmed Alhag Osman  
**Course:** BDA400 — Data Science Tools and Techniques  
**Repository:** https://github.com/ahmedalosman-hub/TechnicalAnalysis

## Contents
- `R/`: separate base-R implementation for each of the nine required indicators.
- `R/prepare_stock_data.R`: optional Yahoo Finance data retrieval using quantmod only for data access.
- `data/portfolio.txt`: AAPL, MSFT, NVDA, TD.TO, and RY.TO, carried forward from prior BDA400 project work.
- `tests/run_tests.R`: deterministic test cases.
- `AlhagOsman_Ahmed_CA_BDA400_A05.pdf`: implementation descriptions, run instructions, and submission checklist.

## Run the tests
Open this folder as the working directory in R/RStudio and run:
```r
source("tests/run_tests.R")
```
Expected success message: `All Assignment 5 indicator checks passed.`

## Optional historical-data download
Internet access is required:
```r
source("R/prepare_stock_data.R")
```
The script saves available OHLCV data frames to `data/stock_data.rds`. quantmod is used only for retrieval; all nine indicator calculations are implemented using base R.

## Indicator notes
- `stdev()` uses the population formula (divide by n), as specified in the assignment, rather than R's sample `sd()` convention.
- `linreg()` follows the start/end index expressions in the supplied pseudocode.
- `rsi()` seeds Wilder averages from the first `period` price changes and applies Wilder smoothing to subsequent changes.
- `stoch_rsi()` follows the supplied pseudocode's normalization over the available non-missing RSI series, then calculates %K and %D using SMA.
- `crossover()` returns `None`, `Up`, or `Down`; `crossunder()` returns `None` initially and `True`/`False` thereafter.

## Validation status
The R scripts and test runner are supplied for execution in R/RStudio. This package does not claim that R execution, live downloads, or the GitHub upload have already occurred. Run the tests locally and verify the results before LMS submission.
