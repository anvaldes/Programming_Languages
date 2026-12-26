// if is an expression: each branch produces a value
def sign(x: Double): String =
  if x > 0 then "positive"
  else if x < 0 then "negative"
  else "zero"

// match compares a value against several cases
def describe(n: Int): String = n match
  case 0 => "zero"
  case k if k < 0 => "negative"
  case k if k < 10 => "a single digit"
  case k if k < 100 => "two digits"
  case _ => "something else"

@main def conditionals(): Unit =
  // if / else if / else
  println(s" 3.5 is ${sign(3.5)}")
  println(s"-2.0 is ${sign(-2.0)}")
  println(s" 0.0 is ${sign(0.0)}")

  // Logical operators: && (and), || (or), ! (not)
  val n = 12
  if n % 2 == 0 && n > 10 then
    println(s"$n is even and greater than 10")

  // No ternary operator: if itself returns a value
  val parity = if n % 2 == 0 then "even" else "odd"
  println(s"$n is $parity")

  println(s"$n is ${describe(n)}")
  println(s"150 is ${describe(150)}")