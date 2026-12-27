# ---------- S3: the simple, most common system ----------

# A "class" is just a list with a class attribute
new_my_vector <- function(values) {
  stopifnot(is.numeric(values))
  structure(list(data = values), class = "my_vector")
}

# print.my_vector is used automatically when printing a my_vector
print.my_vector <- function(x, ...) {
  cat("my_vector[", x$data, "]\n")
  invisible(x)
}

check_same_size <- function(a, b) {
  if (length(a$data) != length(b$data)) {
    stop("vectors must have the same size")
  }
}

# Operator overloading: defines what a + b means
"+.my_vector" <- function(e1, e2) {
  check_same_size(e1, e2)
  new_my_vector(e1$data + e2$data)
}

# A generic function: UseMethod picks the version for each class
dot <- function(a, b) UseMethod("dot")
dot.my_vector <- function(a, b) {
  check_same_size(a, b)
  sum(a$data * b$data)
}

magnitude <- function(v) UseMethod("magnitude")
magnitude.my_vector <- function(v) sqrt(dot(v, v))

# Copy semantics: returns a new object, the original does not change
scaled_by <- function(v, factor) new_my_vector(factor * v$data)

# ---------- S4: the formal system, with declared types ----------

setClass("Shape", representation("VIRTUAL"))
setClass("Circle", contains = "Shape", slots = c(radius = "numeric"))
setClass("Rectangle", contains = "Shape",
         slots = c(width = "numeric", height = "numeric"))

invisible(setGeneric("area", function(shape) standardGeneric("area")))
setMethod("area", "Circle", function(shape) pi * shape@radius^2)
setMethod("area", "Rectangle", function(shape) shape@width * shape@height)

# ---------- Using both ----------

a <- new_my_vector(c(3, 4))
b <- new_my_vector(c(1, 2))

cat("a + b = ")
print(a + b)
cat("a . b =", dot(a, b), "\n")
cat("magnitude of a =", magnitude(a), "\n")

scaled <- scaled_by(a, 2)
cat("scaled = ")
print(scaled)
cat("a is still ")
print(a)

shapes <- list(new("Circle", radius = 1), new("Rectangle", width = 2, height = 3))
for (shape in shapes) {
  cat(sprintf("%s area: %.2f\n", class(shape), area(shape)))
}

# Errors can be caught, like try/except in Python
tryCatch(
  a + new_my_vector(c(1, 2, 3)),
  error = function(e) cat("Error:", conditionMessage(e), "\n")
)

# S4 checks the declared types; S3 would accept anything
tryCatch(
  new("Circle", radius = "one"),
  error = function(e) cat("Error: S4 rejects a radius that is not numeric\n")
)