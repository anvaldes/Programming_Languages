# H(i, j) = 1 / (i + j - 1): outer applies the formula to every pair (i, j)
hilbert <- function(n) outer(1:n, 1:n, function(i, j) 1 / (i + j - 1))

# Gaussian elimination with partial pivoting, written the R way:
# each step updates a whole block of the matrix at once
solve_gauss <- function(A, b) {
  n <- nrow(A)

  # Step 1: make A upper triangular
  for (k in seq_len(n)) {
    # Position of the largest |A[i, k]| for i >= k
    p <- which.max(abs(A[k:n, k])) + k - 1
    if (A[p, k] == 0) stop("matrix is singular")

    # Swap rows k and p
    if (p != k) {
      A[c(k, p), ] <- A[c(p, k), ]
      b[c(k, p)] <- b[c(p, k)]
    }

    # Update every row below k in one operation.
    # The check matters: when k = n, (k + 1):n would count DOWN to n.
    if (k < n) {
      rows <- (k + 1):n
      factors <- A[rows, k] / A[k, k]
      A[rows, rows] <- A[rows, rows] - outer(factors, A[k, rows])
      b[rows] <- b[rows] - factors * b[k]
    }
  }

  # Step 2: back substitution, one dot product per row
  x <- numeric(n)
  for (i in n:1) {
    later <- if (i < n) (i + 1):n else integer(0)
    x[i] <- (b[i] - sum(A[i, later] * x[later])) / A[i, i]
  }
  x
}

# Best of several blocks, in microseconds per call
best_time <- function(f, blocks, repeats) {
  best <- Inf
  for (block in seq_len(blocks)) {
    start <- Sys.time()
    for (r in seq_len(repeats)) f()
    elapsed <- as.numeric(Sys.time() - start, units = "secs")
    best <- min(best, elapsed / repeats * 1e6)
  }
  best
}

own_file <- file("r/03_linear_system/results/r.txt", "w")
lib_file <- file("r/03_linear_system/results/r_solve.txt", "w")
writeLines(c("R (Gaussian elimination)", " n   relative error   time (us)"), own_file)
writeLines(c("R (solve)", " n   relative error   time (us)"), lib_file)
cat(" n    own error     own (us)  solve error  solve (us)\n")

for (n in 1:100) {
  A <- hilbert(n)
  x_true <- rep(1, n)
  b <- as.vector(A %*% x_true)

  x_own <- solve_gauss(A, b)
  # tol = 0: skip R's check that stops on nearly singular matrices
  x_lib <- solve(A, b, tol = 0)
  e_own <- sqrt(sum((x_own - x_true)^2)) / sqrt(sum(x_true^2))
  e_lib <- sqrt(sum((x_lib - x_true)^2)) / sqrt(sum(x_true^2))

  # Our solver is slower, so it gets fewer repetitions
  t_own <- best_time(function() solve_gauss(A, b), blocks = 5, repeats = 20)
  t_lib <- best_time(function() solve(A, b, tol = 0), blocks = 20, repeats = 100)

  writeLines(sprintf("%3d%17.2e%12.3f", n, e_own, t_own), own_file)
  writeLines(sprintf("%3d%17.2e%12.3f", n, e_lib, t_lib), lib_file)
  cat(sprintf("%3d%13.2e%13.3f%13.2e%12.3f\n", n, e_own, t_own, e_lib, t_lib))
}

close(own_file)
close(lib_file)