@main def forLoop(): Unit =
  // until excludes the end: 0, 1, 2, 3, 4
  print("Counting: ")
  for i <- 0 until 5 do
    print(s"$i ")
  println()

  // to includes the end, by sets the step
  print("Countdown: ")
  for i <- 10 to 1 by -2 do
    print(s"$i ")
  println()

  // Visit each element directly
  val values = Vector(1.5, 2.5, 3.0)
  var total = 0.0
  for value <- values do
    total += value
  println(s"Total: $total")

  // Functional style: no mutable variable needed
  println(s"Total with sum: ${values.sum}")

  // Index and value at the same time: indices start at 0
  for (value, i) <- values.zipWithIndex do
    println(s"values($i) = $value")

  // for-yield builds a new collection instead of running statements
  val squares = for i <- 1 to 4 yield i * i
  println(s"Squares: $squares")