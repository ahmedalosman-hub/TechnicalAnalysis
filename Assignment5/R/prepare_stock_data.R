# Optional Yahoo Finance data retrieval. quantmod is used only for data access,
# not for calculating any of the nine technical indicators.
if (!requireNamespace("quantmod", quietly = TRUE)) install.packages("quantmod")
symbols <- readLines("data/portfolio.txt", warn = FALSE)
symbols <- unique(symbols[nzchar(trimws(symbols))])
stock_data <- list()
for (symbol in symbols) {
  tryCatch({
    x <- quantmod::getSymbols(symbol, src = "yahoo", auto.assign = FALSE)
    stock_data[[symbol]] <- data.frame(
      Date = as.Date(zoo::index(x)),
      Open = as.numeric(quantmod::Op(x)),
      High = as.numeric(quantmod::Hi(x)),
      Low = as.numeric(quantmod::Lo(x)),
      Close = as.numeric(quantmod::Cl(x)),
      Volume = as.numeric(quantmod::Vo(x)),
      Adjusted = as.numeric(quantmod::Ad(x))
    )
    message("Downloaded ", symbol, ": ", nrow(stock_data[[symbol]]), " rows")
  }, error = function(e) warning("Could not download ", symbol, ": ", conditionMessage(e)))
}
saveRDS(stock_data, "data/stock_data.rds")
