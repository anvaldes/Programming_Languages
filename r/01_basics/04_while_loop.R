# while: repeat as long as the condition is true
n <- 3
while (n > 0) {
  cat(n, "")
  n <- n - 1
}
cat("liftoff!\n")

# repeat: R's do-while, an endless loop that stops with break
count <- 10
repeat {
  cat("count =", count, "\n")
  count <- count + 1
  if (count >= 10) break
}

# No while-else: return NA (missing value) when nothing is found
find_index <- function(values, wanted) {
  k <- 1
  while (k <= length(values)) {
    if (values[k] == wanted) {
      return(k)
    }
    k <- k + 1
  }
  NA
}

values <- c(4, 8, 15, 16)
for (wanted in c(15, 99)) {
  position <- find_index(values, wanted)
  if (is.na(position)) {
    cat(wanted, "not found\n")
  } else {
    cat(wanted, "found at index", position, "\n")
  }
}

# Built-in alternatives
cat("match(15, values) =", match(15, values), "\n")
cat("which(values > 8) =", which(values > 8), "\n")