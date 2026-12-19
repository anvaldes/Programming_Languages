// Returns the sign of a number as text
fn sign(x: f64) -> &'static str {
    if x > 0.0 {
        "positive"
    } else if x < 0.0 {
        "negative"
    } else {
        "zero"
    }
}

// match: compares a value against several patterns
fn describe(n: i32) -> &'static str {
    match n {
        0 => "zero",
        1..=9 => "a single digit",
        10..=99 => "two digits",
        _ => "something else",
    }
}

fn main() {
    // if / else if / else
    println!(" 3.5 is {}", sign(3.5));
    println!("-2.0 is {}", sign(-2.0));
    println!(" 0.0 is {}", sign(0.0));

    // Logical operators: && (and), || (or), ! (not)
    let n = 12;
    if n % 2 == 0 && n > 10 {
        println!("{} is even and greater than 10", n);
    }

    // No ternary operator: if itself returns a value
    let parity = if n % 2 == 0 { "even" } else { "odd" };
    println!("{} is {}", n, parity);

    println!("{} is {}", n, describe(n));
    println!("{} is {}", 150, describe(150));
}