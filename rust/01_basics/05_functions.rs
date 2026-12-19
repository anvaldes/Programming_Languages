// The last expression is returned
fn square(x: f64) -> f64 {
    x * x
}

// &[f64]: borrows the list to read it, without copying
fn print_values(values: &[f64]) {
    for value in values {
        print!("{} ", value);
    }
    println!();
}

fn mean(values: &[f64]) -> f64 {
    if values.is_empty() {
        return 0.0;
    }
    let mut total = 0.0;
    for value in values {
        total += value;
    }
    total / values.len() as f64
}

// Pass by value: works on a copy, the original does not change
fn double_copy(mut x: f64) {
    x *= 2.0;
    println!("inside double_copy: {}", x);
}

// &mut: borrows the original and is allowed to modify it
fn double_in_place(x: &mut f64) {
    *x *= 2.0;
}

// Returns two values at once
fn min_max(values: &[f64]) -> (f64, f64) {
    let mut lowest = values[0];
    let mut highest = values[0];
    for &value in values {
        if value < lowest {
            lowest = value;
        }
        if value > highest {
            highest = value;
        }
    }
    (lowest, highest)
}

// Without &, the function becomes the owner of the Vec
fn take_ownership(values: Vec<f64>) -> usize {
    values.len()
}  // values is freed here automatically

fn main() {
    println!("square(3) = {}", square(3.0));

    let mut a = 5.0;
    double_copy(a);
    println!("after double_copy: {}", a);
    double_in_place(&mut a);
    println!("after double_in_place: {}", a);

    let values = vec![1.0, 2.0, 6.0];
    print_values(&values);
    println!("mean = {}", mean(&values));

    let (lowest, highest) = min_max(&values);
    println!("lowest: {}, highest: {}", lowest, highest);

    let size = take_ownership(values);
    println!("size = {}", size);
    // print_values(&values);  // does not compile: values was moved
}