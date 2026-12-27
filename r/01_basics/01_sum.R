# Numbers are decimals by default; the L suffix makes an integer
add_integers <- function(a, b) {
  stopifnot(is.integer(a), is.integer(b))
  a + b
}

# No types: works with numbers and with whole vectors
add <- function(a, b) a + b

cat(sprintf("add_integers(2L, 3L)  = %d\n", add_integers(2L, 3L)))
cat(sprintf("add(2, 3)             = %g\n", add(2, 3)))
cat(sprintf("add(1.5, 2.2)         = %g\n", add(1.5, 2.2)))
cat("add(c(1, 2), c(3, 4)) =", add(c(1, 2), c(3, 4)), "\n")