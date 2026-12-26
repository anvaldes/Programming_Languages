// Scala has no while-else or break: the loop stops when found is set
def findIndex(values: Vector[Int], target: Int): Option[Int] =
  var i = 0
  var found: Option[Int] = None
  while found.isEmpty && i < values.length do
    if values(i) == target then found = Some(i)
    i += 1
  found

@main def whileLoop(): Unit =
  // while: repeat as long as the condition is true
  var n = 3
  while n > 0 do
    print(s"$n ")
    n -= 1
  println("liftoff!")

  // Scala 3 has no do-while: put the body inside the condition block
  var count = 10
  while
    println(s"count = $count")
    count += 1
    count < 10
  do ()

  // match handles both possible results
  val values = Vector(4, 8, 15, 16)
  for target <- List(15, 99) do
    findIndex(values, target) match
      case Some(i) => println(s"$target found at index $i")
      case None => println(s"$target not found")