# Relative Strength Index (RSI), Wilder smoothing — base R only
rsi <- function(data, period) {
  if (!is.numeric(data) || length(data) < 2L) stop("data must be a numeric vector with at least two values")
  if (length(period) != 1L || is.na(period) || period < 1 || period != as.integer(period)) stop("period must be a positive integer")
  period <- as.integer(period)
  if (length(data) <= period) stop("data must contain more than period observations")
  if (any(!is.finite(data))) stop("data must contain only finite values")
  diff_values <- diff(data)
  gains <- pmax(diff_values, 0)
  losses <- pmax(-diff_values, 0)
  avg_gain <- sum(gains[seq_len(period)]) / period
  avg_loss <- sum(losses[seq_len(period)]) / period
  rsi_values <- rep(NA_real_, length(data))
  if (avg_loss == 0) rsi_values[period + 1L] <- if (avg_gain == 0) 50 else 100
  else rsi_values[period + 1L] <- 100 - (100 / (1 + avg_gain / avg_loss))
  if (length(data) > period + 1L) {
    for (i in (period + 2L):length(data)) {
      j <- i - 1L
      avg_gain <- (avg_gain * (period - 1) + gains[j]) / period
      avg_loss <- (avg_loss * (period - 1) + losses[j]) / period
      if (avg_loss == 0) rsi_values[i] <- if (avg_gain == 0) 50 else 100
      else rsi_values[i] <- 100 - (100 / (1 + avg_gain / avg_loss))
    }
  }
  return(rsi_values)
}
