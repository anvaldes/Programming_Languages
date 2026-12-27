library(parallel)  # included with R, no installation needed

# Vectorized: all terms from start to stop - 1 at once
partial_sum <- function(start, stop, h) {
  x <- ((start:(stop - 1)) + 0.5) * h
  sum(4 / (1 + x * x)) * h
}

# Loop version, one term at a time
loop_sum <- function(start, stop, h) {
  total <- 0
  for (i in start:(stop - 1)) {
    x <- (i + 0.5) * h
    total <- total + 4 / (1 + x * x)
  }
  total * h
}

# Best time of several runs, plus the last result
time_best <- function(f, repeats = 3) {
  best <- Inf
  for (r in seq_len(repeats)) {
    elapsed <- system.time(value <- f())[["elapsed"]]
    best <- min(best, elapsed)
  }
  list(value = value, time = best)
}

n <- 50e6
h <- 1 / n

# The sum is split into chunks of 5 million terms
chunk <- 5e6
starts <- seq(0, n - chunk, by = chunk)
stops <- starts + chunk

cat("R, n =", format(n, scientific = FALSE), ", cores:", detectCores(), "\n")

# 1) Plain loop: too slow for all terms, so we time 1/100 and scale up
res <- time_best(function() loop_sum(0, n / 100, 100 / n), repeats = 1)
cat(sprintf("loop (estimated):  pi: %.8f  time: %8.4f s\n", res$value, res$time * 100))

# 2) Vectorized, one process: each chunk is computed with no loop
res <- time_best(function() sum(mapply(partial_sum, starts, stops, MoreArgs = list(h = h))))
cat(sprintf("vectorized:        pi: %.8f  time: %8.4f s\n", res$value, res$time))

# 3) Vectorized and split among several processes
for (workers in c(1, 2, 4, 8)) {
  res <- time_best(function() {
    parts <- mclapply(seq_along(starts),
                      function(k) partial_sum(starts[k], stops[k], h),
                      mc.cores = workers)
    sum(unlist(parts))
  })
  cat(sprintf("workers: %d          pi: %.8f  time: %8.4f s\n", workers, res$value, res$time))
}