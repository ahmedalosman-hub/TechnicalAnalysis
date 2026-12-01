# BDA400 - Assignment 2
# Technical Analysis using R

# 1. Install required packages
required_packages <- c("quantmod", "TTR", "ggplot2")

new_packages <- required_packages[
  !(required_packages %in% installed.packages()[, "Package"])
]

if (length(new_packages) > 0) {
  install.packages(new_packages)
}

# 2. Load packages
library(quantmod)
library(TTR)
library(ggplot2)

# 3. Create portfolio.txt
stock_symbols <- c("AAPL", "MSFT", "NVDA")

writeLines(stock_symbols, "portfolio.txt")

# 4. Read stock symbols
portfolio <- readLines("portfolio.txt")

print(portfolio)
# 5. Function to load stock data
load_stock_data <- function(file_name = "portfolio.txt") {
  
  symbols <- readLines(file_name)
  stock_data <- list()
  
  for (symbol in symbols) {
    
    data <- getSymbols(
      symbol,
      src = "yahoo",
      auto.assign = FALSE
    )
    
    stock_data[[symbol]] <- data
  }
  
  return(stock_data)
}


# 6. Function to calculate basic statistics
calculate_statistics <- function(stock_data) {
  
  results <- list()
  
  for (symbol in names(stock_data)) {
    
    data <- stock_data[[symbol]]
    closing_prices <- as.numeric(Cl(data))
    closing_prices <- na.omit(closing_prices)
    
    moving_average <- SMA(closing_prices, n = 20)
    
    statistical_mode <- function(x) {
      values <- unique(x)
      values[which.max(tabulate(match(x, values)))]
    }
    
    results[[symbol]] <- data.frame(
      Stock = symbol,
      Mean = mean(closing_prices),
      Mode = statistical_mode(round(closing_prices, 2)),
      Median = median(closing_prices),
      Standard_Deviation = sd(closing_prices),
      Moving_Average = tail(moving_average, 1)
    )
  }
  
  return(do.call(rbind, results))
}


# 7. Load stock data
stocks <- load_stock_data()

# 8. Calculate statistics
stock_statistics <- calculate_statistics(stocks)

# 9. Display results
print(stock_statistics)

# 10. Display stock data
print(head(stocks$AAPL))
print(head(stocks$MSFT))
print(head(stocks$NVDA))
