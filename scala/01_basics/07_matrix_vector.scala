// All rows stored one after another in a single Array
class Matrix(val rows: Int, val cols: Int):
  private val data = Array.fill(rows * cols)(0.0)

  // apply enables reading with A(i, j)
  def apply(i: Int, j: Int): Double = data(i * cols + j)

  // update enables writing with A(i, j) = value
  def update(i: Int, j: Int, value: Double): Unit =
    data(i * cols + j) = value

  // Row i as a separate collection
  def row(i: Int): IndexedSeq[Double] = (0 until cols).map(j => apply(i, j))

// Imperative version: two loops, like in C++
def multiply(a: Matrix, x: Array[Double]): Array[Double] =
  require(a.cols == x.length, "columns of A must match the length of x")
  val y = Array.fill(a.rows)(0.0)
  for i <- 0 until a.rows do
    // y(i) is the dot product of row i and x
    for j <- 0 until a.cols do
      y(i) += a(i, j) * x(j)
  y

// Functional version: each row becomes its dot product with x
def multiplyFunctional(a: Matrix, x: Array[Double]): IndexedSeq[Double] =
  require(a.cols == x.length, "columns of A must match the length of x")
  (0 until a.rows).map(i => a.row(i).zip(x).map((aij, xj) => aij * xj).sum)

@main def matrixVector(): Unit =
  // Fill A with 1, 2, 3, 4, 5, 6
  val a = Matrix(2, 3)
  var next = 1.0
  for i <- 0 until a.rows; j <- 0 until a.cols do
    a(i, j) = next
    next += 1.0

  val x = Array(1.0, 2.0, 3.0)
  println(s"imperative: ${multiply(a, x).mkString("[", ", ", "]")}")
  println(s"functional: ${multiplyFunctional(a, x).mkString("[", ", ", "]")}")

  try
    multiply(a, Array(1.0, 2.0))
  catch
    case e: IllegalArgumentException => println(s"Error: ${e.getMessage}")