# if / else if / else
sign_name <- function(x) {
  if (x > 0) {
    "positive"
  } else if (x < 0) {
    "negative"
  } else {
    "zero"
  }
}

cat(" 3.5 is", sign_name(3.5), "\n")
cat("-2.0 is", sign_name(-2.0), "\n")
cat(" 0.0 is", sign_name(0.0), "\n")

# Logical operators: && (and), || (or), ! (not)
n <- 12
if (n %% 2 == 0 && n > 10) {
  cat(n, "is even and greater than 10\n")
}

# if returns a value, so it works like a ternary operator
parity <- if (n %% 2 == 0) "even" else "odd"
cat(n, "is", parity, "\n")

# switch compares one value against several cases
for (day in c("Saturday", "Monday")) {
  kind <- switch(day,
    Saturday = ,
    Sunday = "a weekend day",
    "a weekday"
  )
  cat(day, "is", kind, "\n")
}

# Vectorized conditions: one result for each element
values <- c(-2, 5, 0, 8, -1)
cat("values > 0:", values > 0, "\n")
cat("positives: ", values[values > 0], "\n")
cat("count:     ", sum(values > 0), "\n")
cat("ifelse:    ", ifelse(values > 0, "pos", "not"), "\n")