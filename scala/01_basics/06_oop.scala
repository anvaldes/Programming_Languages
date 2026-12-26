import scala.math.{Pi, sqrt}

// The constructor parameters go right after the class name
class MyVector(private val data: Vector[Double]):
  def size: Int = data.length

  private def checkSameSize(other: MyVector): Unit =
    require(size == other.size, "vectors must have the same size")

  def dot(other: MyVector): Double =
    checkSameSize(other)
    data.zip(other.data).map((x, y) => x * y).sum

  def norm: Double = sqrt(dot(this))

  // Immutable style: returns a new vector instead of modifying this one
  def scale(factor: Double): MyVector = MyVector(data.map(_ * factor))

  // Operator overloading: + is just a method with a symbolic name
  def +(other: MyVector): MyVector =
    checkSameSize(other)
    MyVector(data.zip(other.data).map((x, y) => x + y))

  // Defines how the object is printed
  override def toString: String = data.mkString("MyVector(", ", ", ")")

// sealed: every Shape must be defined in this file
sealed trait Shape:
  def area: Double

// case class: a data class with equality, printing and pattern matching built in
case class Circle(radius: Double) extends Shape:
  def area: Double = Pi * radius * radius

case class Rectangle(width: Double, height: Double) extends Shape:
  def area: Double = width * height

// Pattern matching takes the object apart into its fields
def describe(shape: Shape): String = shape match
  case Circle(r) => s"circle with radius $r"
  case Rectangle(w, h) if w == h => s"square with side $w"
  case Rectangle(w, h) => s"rectangle $w x $h"

@main def oop(): Unit =
  val a = MyVector(Vector(3.0, 4.0))
  val b = MyVector(Vector(1.0, 2.0))

  println(s"a + b = ${a + b}")
  println(s"a . b = ${a.dot(b)}")
  println(s"norm of a = ${a.norm}")

  val scaled = a.scale(2.0)
  println(s"scaled = $scaled, a is still $a")

  val shapes = List(Circle(1.0), Rectangle(2.0, 3.0), Rectangle(2.0, 2.0))
  for shape <- shapes do
    println(f"${describe(shape)}: area ${shape.area}%.2f")

  println(s"Circle(1.0) == Circle(1.0): ${Circle(1.0) == Circle(1.0)}")

  // Errors can be caught, like try/except in Python
  try
    a + MyVector(Vector(1.0, 2.0, 3.0))
  catch
    case e: IllegalArgumentException => println(s"Error: ${e.getMessage}")