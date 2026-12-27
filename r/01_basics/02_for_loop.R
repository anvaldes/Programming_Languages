# 0:4 includes both ends: 0, 1, 2, 3, 4
cat("Counting: ")
for (i in 0:4) {
  cat(i, "")
}
cat("\n")

# seq() allows a custom step
cat("Countdown: ")
for (i in seq(10, 1, by = -2)) {
  cat(i, "")
}
cat("\n")

# Visit each element: indices start at 1
values <- c(1.5, 2.5, 3.0)
total <- 0
for (k in seq_along(values)) {
  total <- total + values[k]
}
cat("Total:", total, "\n")

# Built-in function: no loop needed
cat("Total with sum:", sum(values), "\n")

# for can also take each value directly
for (value in values) {
  cat("value =", value, "\n")
}

# Vectorized: the operation applies to the whole vector at once
squares <- (1:4)^2
cat("Squares:", squares, "\n")