# Stochastic RSI — base R only; requires rsi() and sma()
# Normalizes over all available RSI values, following the supplied pseudocode.
stoch_rsi <- function(data, period, k_period, d_period) {
  rsi_values <- rsi(data, period)
  valid_rsi <- rsi_values[!is.na(rsi_values)]
  if (length(valid_rsi) == 0L) stop("Not enough data to calculate RSI")
  min_rsi <- min(valid_rsi)
  max_rsi <- max(valid_rsi)
  if (max_rsi == min_rsi) stoch_values <- rep(0, length(valid_rsi))
  else stoch_values <- (valid_rsi - min_rsi) / (max_rsi - min_rsi)
  if (length(stoch_values) < k_period) stop("Not enough RSI values for k_period")
  k_line <- sma(stoch_values, k_period)
  if (length(k_line) < d_period) stop("Not enough %K values for d_period")
  d_line <- sma(k_line, d_period)
  return(list(k_line = k_line, d_line = d_line))
}
