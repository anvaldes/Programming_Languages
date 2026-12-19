use std::time::Instant;

const MAX_N: usize = 100;

// H(i, j) = 1 / (i + j + 1), stored row by row
fn hilbert(h: &mut [f64], n: usize) {
    for i in 0..n {
        for j in 0..n {
            h[i * n + j] = 1.0 / (i + j + 1) as f64;
        }
    }
}

// y = A * x
fn multiply(a: &[f64], x: &[f64], y: &mut [f64], n: usize) {
    for i in 0..n {
        let mut total = 0.0;
        for j in 0..n {
            total += a[i * n + j] * x[j];
        }
        y[i] = total;
    }
}

// Gaussian elimination with partial pivoting. A and b are overwritten.
fn solve(a: &mut [f64], b: &mut [f64], x: &mut [f64], n: usize) -> Result<(), &'static str> {
    // Step 1: make A upper triangular
    for k in 0..n {
        // Use the largest value in column k as pivot
        let mut pivot = k;
        for i in (k + 1)..n {
            if a[i * n + k].abs() > a[pivot * n + k].abs() {
                pivot = i;
            }
        }
        if a[pivot * n + k] == 0.0 {
            return Err("matrix is singular");
        }

        // Swap rows k and pivot
        if pivot != k {
            for j in 0..n {
                a.swap(k * n + j, pivot * n + j);
            }
            b.swap(k, pivot);
        }

        // Create zeros below the pivot
        for i in (k + 1)..n {
            let factor = a[i * n + k] / a[k * n + k];
            for j in k..n {
                a[i * n + j] -= factor * a[k * n + j];
            }
            b[i] -= factor * b[k];
        }
    }

    // Step 2: back substitution, from the last row to the first
    for i in (0..n).rev() {
        let mut total = b[i];
        for j in (i + 1)..n {
            total -= a[i * n + j] * x[j];
        }
        x[i] = total / a[i * n + i];
    }
    Ok(())
}

// ||x - x_true|| / ||x_true||
fn relative_error(x: &[f64], x_true: &[f64]) -> f64 {
    let mut difference = 0.0;
    let mut reference = 0.0;
    for i in 0..x.len() {
        difference += (x[i] - x_true[i]) * (x[i] - x_true[i]);
        reference += x_true[i] * x_true[i];
    }
    (difference / reference).sqrt()
}

fn main() {
    // Reserve memory once for the largest size
    let mut h = vec![0.0; MAX_N * MAX_N];
    let mut work_a = vec![0.0; MAX_N * MAX_N];
    let mut b = vec![0.0; MAX_N];
    let mut work_b = vec![0.0; MAX_N];
    let mut x = vec![0.0; MAX_N];
    let x_true = vec![1.0; MAX_N];

    println!("Rust (Gaussian elimination)");
    println!(" n   relative error   time (us)");

    for n in 1..=MAX_N {
        let size = n * n;
        hilbert(&mut h[..size], n);
        multiply(&h[..size], &x_true[..n], &mut b[..n], n);

        // Time several blocks and keep the best one, in microseconds.
        // Each solve works on fresh copies, because solve overwrites them.
        let mut best = f64::INFINITY;
        for _ in 0..20 {
            let start = Instant::now();
            for _ in 0..100 {
                work_a[..size].copy_from_slice(&h[..size]);
                work_b[..n].copy_from_slice(&b[..n]);
                solve(&mut work_a[..size], &mut work_b[..n], &mut x[..n], n)
                    .expect("matrix is singular");
            }
            best = best.min(start.elapsed().as_secs_f64() / 100.0 * 1e6);
        }

        let error = relative_error(&x[..n], &x_true[..n]);
        println!("{:2}{:17.2e}{:12.3}", n, error, best);
    }
}