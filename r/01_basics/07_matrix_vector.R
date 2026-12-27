# Each y[i] is the dot product of row i and x
multiply_by_rows <- function(A, x) {
  stopifnot(ncol(A) == length(x))
  y <- numeric(nrow(A))
  for (i in seq_len(nrow(A))) {
    for (j in seq_len(ncol(A))) {
      y[i] <- y[i] + A[i, j] * x[j]
    }
  }
  y
}

# Same operations, following the column order of memory
multiply_by_columns <- function(A, x) {
  stopifnot(ncol(A) == length(x))
  y <- numeric(nrow(A))
  for (j in seq_len(ncol(A))) {
    for (i in seq_len(nrow(A))) {
      y[i] <- y[i] + A[i, j] * x[j]
    }
  }
  y
}

# Best of 3 runs, in seconds
best_time <- function(f) {
  min(replicate(3, system.time(f())[["elapsed"]]))
}

# matrix() fills by columns; byrow = TRUE fills by rows instead
A <- matrix(c(1, 2, 3, 4, 5, 6), nrow = 2, byrow = TRUE)
x <- c(1, 2, 3)

cat("by rows:   ", multiply_by_rows(A, x), "\n")
cat("by columns:", multiply_by_columns(A, x), "\n")
cat("A %*% x:   ", as.vector(A %*% x), "\n")

# Same result, very different speed
n <- 1000
B <- matrix(runif(n * n), nrow = n)
z <- runif(n)

t_rows <- best_time(function() multiply_by_rows(B, z))
t_columns <- best_time(function() multiply_by_columns(B, z))
t_builtin <- best_time(function() B %*% z)

cat("\nn =", n, "\n")
cat(sprintf("loops by rows:    %10.3f ms\n", t_rows * 1000))
cat(sprintf("loops by columns: %10.3f ms\n", t_columns * 1000))
cat(sprintf("A %%*%% x (built-in): %7.3f ms\n", t_builtin * 1000))