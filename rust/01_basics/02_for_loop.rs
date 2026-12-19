fn main() {
    // Ranges: 0..5 goes from 0 to 4 (the end is not included)
    print!("Counting: ");
    for i in 0..5 {
        print!("{} ", i);
    }
    println!();

    // Countdown by 2: reverse the range and take every second value
    print!("Countdown: ");
    for i in (2..=10).rev().step_by(2) {
        print!("{} ", i);
    }
    println!();

    // Visit each element directly
    let values = vec![1.5, 2.5, 3.0];
    let mut total = 0.0;
    for value in &values {
        total += value;
    }
    println!("Total: {}", total);

    // Index and value at the same time: indices start at 0
    for (i, value) in values.iter().enumerate() {
        println!("values[{}] = {}", i, value);
    }
}