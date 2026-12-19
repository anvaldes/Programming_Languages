use std::thread;
use std::time::Instant;

// Adds the terms from start to end (end not included)
fn partial_sum(start: usize, end: usize, h: f64) -> f64 {
    let mut total = 0.0;
    for i in start..end {
        let x = (i as f64 + 0.5) * h;
        total += 4.0 / (1.0 + x * x);
    }
    total * h
}

// Approximates pi by splitting the sum among several threads
fn compute_pi(n: usize, num_workers: usize) -> f64 {
    let h = 1.0 / n as f64;

    // Start the threads: each one returns its partial result
    let handles: Vec<_> = (0..num_workers)
        .map(|w| {
            let start = n * w / num_workers;
            let end = n * (w + 1) / num_workers;
            thread::spawn(move || partial_sum(start, end, h))
        })
        .collect();

    // join waits for each thread and gives back its result
    handles.into_iter().map(|handle| handle.join().unwrap()).sum()
}

fn main() {
    let n = 50_000_000;
    println!("Rust, n = {}", n);

    for num_workers in [1, 2, 4, 8] {
        let mut pi = 0.0;
        let mut best = f64::INFINITY;

        // Repeat and keep the best time to reduce noise
        for _ in 0..5 {
            let start = Instant::now();
            pi = compute_pi(n, num_workers);
            best = best.min(start.elapsed().as_secs_f64());
        }

        println!("workers: {}  pi: {:.8}  time: {:.4} s", num_workers, pi, best);
    }
}