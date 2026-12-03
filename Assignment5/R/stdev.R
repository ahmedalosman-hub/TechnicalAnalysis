# Population Standard Deviation — base R only; divides by n as specified in the assignment
stdev <- function(data) {
  if (!is.numeric(data) || length(data) == 0L) stop("data must be a non-empty numeric vector")
  if (any(!is.finite(data))) stop("data must contain only finite values")
  mean_value <- sum(data) / length(data)
  diff_values <- data - mean_value
  squared_diff <- diff_values * diff_values
  variance <- sum(squared_diff) / length(squared_diff)
  return(sqrt(variance))
}
