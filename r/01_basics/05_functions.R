# The last expression is returned
square <- function(x) x^2

my_mean <- function(values) {
  if (length(values) == 0) return(0)
  sum(values) / length(values)
}

# Arguments are copies: changing x inside does not change the original
double_copy <- function(x) {
  x <- 2 * x
  cat("inside double_copy:", x, "\n")
}

doubled <- function(x) 2 * x

# Several results: return a named list
min_max <- function(values) {
  list(lowest = min(values), highest = max(values))
}

# Default argument
scaled <- function(x, factor = 10) factor * x

# Higher-order function: receives another function as argument
apply_twice <- function(f, x) f(f(x))

cat("square(3) =", square(3), "\n")
cat("square(c(1, 2, 3)) =", square(c(1, 2, 3)), "\n")

a <- 5
double_copy(a)
cat("after double_copy:", a, "\n")
a <- doubled(a)
cat("after a <- doubled(a):", a, "\n")

values <- c(1, 2, 6)
cat("mean =", my_mean(values), "\n")

result <- min_max(values)
cat(sprintf("lowest: %g, highest: %g\n", result$lowest, result$highest))

cat("scaled(2) =", scaled(2), "\n")
cat("scaled(2, 3) =", scaled(2, 3), "\n")
cat("scaled(2, factor = 3) =", scaled(2, factor = 3), "\n")

# Anonymous functions: \(x) is short for function(x)
plus_one <- \(x) x + 1
cat("plus_one(4) =", plus_one(4), "\n")
cat("apply_twice(square, 3) =", apply_twice(square, 3), "\n")
cat("sapply(1:4, \\(x) x * 10) =", sapply(1:4, \(x) x * 10), "\n")