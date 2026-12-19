use std::fmt;
use std::ops::Add;

// A struct only stores data
struct MyVector {
    data: Vec<f64>,
}

// Methods go in a separate impl block
impl MyVector {
    // Rust's version of a constructor: a regular function named new
    fn new(data: Vec<f64>) -> Self {
        MyVector { data }
    }

    fn len(&self) -> usize {
        self.data.len()
    }

    // Result: Ok(value) on success, Err(message) on error
    fn check_same_size(&self, other: &MyVector) -> Result<(), String> {
        if self.len() != other.len() {
            Err(String::from("vectors must have the same size"))
        } else {
            Ok(())
        }
    }

    fn dot(&self, other: &MyVector) -> Result<f64, String> {
        self.check_same_size(other)?;  // ? returns the error early
        let mut total = 0.0;
        for i in 0..self.len() {
            total += self.data[i] * other.data[i];
        }
        Ok(total)
    }

    fn norm(&self) -> f64 {
        self.dot(self).unwrap().sqrt()
    }

    // &mut self: this method modifies the object
    fn scale(&mut self, factor: f64) {
        for value in &mut self.data {
            *value *= factor;
        }
    }
}

// Operator overloading: defines what &a + &b means
impl Add for &MyVector {
    type Output = Result<MyVector, String>;

    fn add(self, other: &MyVector) -> Self::Output {
        self.check_same_size(other)?;
        let data = self.data.iter().zip(&other.data).map(|(x, y)| x + y).collect();
        Ok(MyVector::new(data))
    }
}

// Defines how the vector is printed with {}
impl fmt::Display for MyVector {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(f, "{:?}", self.data)
    }
}

// A trait lists methods that several types promise to have
trait Shape {
    fn name(&self) -> &str;
    fn area(&self) -> f64;
}

struct Circle {
    radius: f64,
}

struct Rectangle {
    width: f64,
    height: f64,
}

impl Shape for Circle {
    fn name(&self) -> &str {
        "Circle"
    }
    fn area(&self) -> f64 {
        std::f64::consts::PI * self.radius * self.radius
    }
}

impl Shape for Rectangle {
    fn name(&self) -> &str {
        "Rectangle"
    }
    fn area(&self) -> f64 {
        self.width * self.height
    }
}

fn main() {
    let mut a = MyVector::new(vec![3.0, 4.0]);
    let b = MyVector::new(vec![1.0, 2.0]);

    match &a + &b {
        Ok(c) => println!("a + b = {}", c),
        Err(e) => println!("Error: {}", e),
    }

    println!("a . b = {}", a.dot(&b).unwrap());
    println!("norm of a = {}", a.norm());

    a.scale(2.0);
    println!("a after scale = {}", a);

    // Different types in one list, as long as they implement Shape
    let shapes: Vec<Box<dyn Shape>> = vec![
        Box::new(Circle { radius: 1.0 }),
        Box::new(Rectangle { width: 2.0, height: 3.0 }),
    ];
    for shape in &shapes {
        println!("{} area: {:.2}", shape.name(), shape.area());
    }

    // Errors are values: check them with if let or match
    let d = MyVector::new(vec![1.0, 2.0, 3.0]);
    if let Err(e) = &a + &d {
        println!("Error: {}", e);
    }
}