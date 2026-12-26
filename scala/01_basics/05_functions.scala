// Short function: the expression after = is the result
def square(x: Double): Double = x * x

def mean(values: Seq[Double]): Double =
  if values.isEmpty then 0.0
  else values.sum / values.length

// Parameters are val: reassigning x inside is not allowed
def doubled(x: Double): Double = 2 * x

// Array is mutable, so the function can change the original
def doubleInPlace(values: Array[Double]): Unit =
  for i <- values.indices do
    values(i) *= 2

// Default argument
def scale(x: Double, factor: Double = 10.0): Double = factor * x

// Returns two values at once
def minMax(values: Seq[Double]): (Double, Double) =
  (values.min, values.max)

// Higher-order function: receives another function as argument
def applyTwice(f: Double => Double, x: Double): Double = f(f(x))

@main def functions(): Unit =
  println(s"square(3) = ${square(3)}")

  val a = 5.0
  println(s"doubled(a) = ${doubled(a)}, a is still $a")

  val values = Array(1.0, 2.0, 6.0)
  println(s"mean = ${mean(values.toSeq)}")
  doubleInPlace(values)
  println(s"after doubleInPlace: ${values.mkString("[", ", ", "]")}")

  println(s"scale(2) = ${scale(2)}")
  println(s"scale(2, 3) = ${scale(2, 3)}")
  println(s"scale(2, factor = 3) = ${scale(2, factor = 3)}")

  val (lowest, highest) = minMax(values.toSeq)
  println(s"lowest: $lowest, highest: $highest")

  // Functions are values: they can be stored and passed around
  println(s"applyTwice(square, 3) = ${applyTwice(square, 3)}")
  println(s"squares: ${Vector(1.0, 2.0, 3.0).map(square)}")
  println(s"plus one: ${Vector(1.0, 2.0, 3.0).map(x => x + 1)}")