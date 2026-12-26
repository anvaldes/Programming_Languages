import java.util.Locale

val MaxN = 100

// H(i, j) = 1 / (i + j + 1), stored row by row
def hilbert(h: Array[Double], n: Int): Unit =
  for i <- 0 until n; j <- 0 until n do
    h(i * n + j) = 1.0 / (i + j + 1)

// y = A * x
def multiply(a: Array[Double], x: Array[Double], y: Array[Double], n: Int): Unit =
  for i <- 0 until n do
    var total = 0.0
    for j <- 0 until n do
      total += a(i * n + j) * x(j)
    y(i) = total

// Gaussian elimination with partial pivoting. A and b are overwritten.
// while loops are used because they are the fastest loops on the JVM.
def solve(a: Array[Double], b: Array[Double], x: Array[Double], n: Int): Unit =
  // Step 1: make A upper triangular
  var k = 0
  while k < n do
    // Use the largest value in column k as pivot
    var pivot = k
    var i = k + 1
    while i < n do
      if math.abs(a(i * n + k)) > math.abs(a(pivot * n + k)) then pivot = i
      i += 1
    if a(pivot * n + k) == 0.0 then
      throw ArithmeticException("matrix is singular")

    // Swap rows k and pivot
    if pivot != k then
      var j = 0
      while j < n do
        val temp = a(k * n + j)
        a(k * n + j) = a(pivot * n + j)
        a(pivot * n + j) = temp
        j += 1
      val temp = b(k)
      b(k) = b(pivot)
      b(pivot) = temp

    // Create zeros below the pivot
    i = k + 1
    while i < n do
      val factor = a(i * n + k) / a(k * n + k)
      var j = k
      while j < n do
        a(i * n + j) -= factor * a(k * n + j)
        j += 1
      b(i) -= factor * b(k)
      i += 1
    k += 1

  // Step 2: back substitution, from the last row to the first
  var r = n - 1
  while r >= 0 do
    var total = b(r)
    var j = r + 1
    while j < n do
      total -= a(r * n + j) * x(j)
      j += 1
    x(r) = total / a(r * n + r)
    r -= 1

// ||x - x_true|| / ||x_true||
def relativeError(x: Array[Double], xTrue: Array[Double], n: Int): Double =
  var difference = 0.0
  var reference = 0.0
  for i <- 0 until n do
    difference += (x(i) - xTrue(i)) * (x(i) - xTrue(i))
    reference += xTrue(i) * xTrue(i)
  math.sqrt(difference / reference)

@main def hilbertMain(): Unit =
  // Reserve memory once for the largest size
  val h = new Array[Double](MaxN * MaxN)
  val workA = new Array[Double](MaxN * MaxN)
  val b = new Array[Double](MaxN)
  val workB = new Array[Double](MaxN)
  val x = new Array[Double](MaxN)
  val xTrue = Array.fill(MaxN)(1.0)

  // Each solve works on fresh copies, because solve overwrites them
  def solveOnCopies(n: Int): Unit =
    System.arraycopy(h, 0, workA, 0, n * n)
    System.arraycopy(b, 0, workB, 0, n)
    solve(workA, workB, x, n)

  // Warm-up: lets the JVM compile solve before measuring
  for n <- 1 to MaxN do
    hilbert(h, n)
    multiply(h, xTrue, b, n)
    for _ <- 1 to 50 do solveOnCopies(n)

  println("Scala (Gaussian elimination)")
  println(" n   relative error   time (us)")

  for n <- 1 to MaxN do
    hilbert(h, n)
    multiply(h, xTrue, b, n)

    // Time several blocks and keep the best one, in microseconds
    var best = Double.MaxValue
    for _ <- 1 to 20 do
      val start = System.nanoTime()
      for _ <- 1 to 100 do solveOnCopies(n)
      best = best.min((System.nanoTime() - start) / 100.0 / 1e3)

    val error = relativeError(x, xTrue, n)
    // Locale.US forces a dot as decimal separator
    println("%2d%17.2e%12.3f".formatLocal(Locale.US, n, error, best))