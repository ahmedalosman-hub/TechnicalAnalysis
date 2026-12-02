# BDA400 Assignment 6 – Technical Analysis Dashboard Using R Shiny

## Project Overview
This project is an interactive Stock Portfolio Technical Analysis Dashboard developed using R and Shiny. It allows users to explore stock price data and analyze technical indicators for three stocks: Apple (AAPL), Microsoft (MSFT), and NVIDIA (NVDA).

## Features
- Select between AAPL, MSFT, and NVDA.
- Choose a custom date range.
- Select Daily, Weekly, or Monthly time frames.
- Display Line, Area, and Candlestick charts.
- Calculate and display a 20-day Moving Average.
- Calculate the Relative Strength Index (RSI).
- Calculate the Moving Average Convergence Divergence (MACD).
- Display Buy, Sell, and Hold trading signals.
- View the latest 20 trading records in an interactive table.

## Required R Packages
- shiny
- quantmod
- TTR
- ggplot2
- plotly
- DT
- xts

## How to Run the Application

1. Open RStudio.
2. Open the `app.R` file.
3. Install the required packages if they are not already installed.
4. Run the application using the Run App button.

To install the packages, use:

```r
install.packages(c("shiny", "quantmod", "TTR", "ggplot2", "plotly", "DT", "xts"))
```

## Data Source
Stock market data is retrieved from Yahoo Finance using the `quantmod` package.

## Project Files
- `app.R` – Main R Shiny application source code.
- `README.md` – Project description and instructions.

## Disclaimer
This dashboard is for educational purposes only. Trading signals are generated using technical indicators and should not be considered financial advice.
