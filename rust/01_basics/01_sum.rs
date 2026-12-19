use std::ops::Add;

// Typed version: only accepts 32-bit integers
fn add_integers(a: i32, b: i32) -> i32 {
    a + b
}

// Generic version: works with any type T that supports +
fn add<T: Add<Output = T>>(a: T, b: T) -> T {
    a + b
}

fn main() {
    println!("add_integers(2, 3) = {}", add_integers(2, 3));
    println!("add(2, 3)          = {}", add(2, 3));
    println!("add(1.5, 2.2)      = {}", add(1.5, 2.2));

    // add(2, 3.5) does not compile: Rust never converts types automatically
}