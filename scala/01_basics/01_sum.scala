// Typed version: only accepts integers
def addIntegers(a: Int, b: Int): Int = a + b

// Generic version: works with any numeric type
def add[T](a: T, b: T)(using num: Numeric[T]): T =
  num.plus(a, b)

@main def sum(): Unit =
  println(s"addIntegers(2, 3) = ${addIntegers(2, 3)}")
  println(s"add(2, 3)         = ${add(2, 3)}")
  println(s"add(1.5, 2.2)     = ${add(1.5, 2.2)}")