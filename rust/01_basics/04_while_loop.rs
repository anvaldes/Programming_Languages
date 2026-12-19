// Rust has no while-else: return Some(index) if found, None otherwise
fn find_index(values: &[i32], target: i32) -> Option<usize> {
    let mut i = 0;
    while i < values.len() {
        if values[i] == target {
            return Some(i);
        }
        i += 1;
    }
    None
}

fn main() {
    // while: repeat as long as the condition is true
    let mut n = 3;
    while n > 0 {
        print!("{} ", n);
        n -= 1;
    }
    println!("liftoff!");

    // Rust has no do-while: loop runs forever until break
    let mut count = 10;
    loop {
        println!("count = {}", count);
        count += 1;
        if count >= 10 {
            break;
        }
    }

    // match handles both possible results of find_index
    let values = [4, 8, 15, 16];
    for target in [15, 99] {
        match find_index(&values, target) {
            Some(i) => println!("{} found at index {}", target, i),
            None => println!("{} not found", target),
        }
    }
}