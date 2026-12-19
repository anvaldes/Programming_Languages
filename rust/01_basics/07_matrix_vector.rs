use std::ops::{Index, IndexMut};

// All rows stored one after another in a single Vec
struct Matrix {
    rows: usize,
    cols: usize,
    data: Vec<f64>,
}

impl Matrix {
    // Creates a rows x cols matrix filled with zeros
    fn new(rows: usize, cols: usize) -> Self {
        Matrix { rows, cols, data: vec![0.0; rows * cols] }
    }
}

// Read access: A[(i, j)]
impl Index<(usize, usize)> for Matrix {
    type Output = f64;

    fn index(&self, (i, j): (usize, usize)) -> &f64 {
        &self.data[i * self.cols + j]
    }
}

// Write access: A[(i, j)] = 5.0
impl IndexMut<(usize, usize)> for Matrix {
    fn index_mut(&mut self, (i, j): (usize, usize)) -> &mut f64 {
        &mut self.data[i * self.cols + j]
    }
}

// Computes y = A * x
fn multiply(a: &Matrix, x: &[f64]) -> Result<Vec<f64>, String> {
    if a.cols != x.len() {
        return Err(String::from("columns of A must match the length of x"));
    }

    let mut y = vec![0.0; a.rows];
    for i in 0..a.rows {
        // y[i] is the dot product of row i and x
        for j in 0..a.cols {
            y[i] += a[(i, j)] * x[j];
        }
    }
    Ok(y)
}

fn main() {
    // Fill A with 1, 2, 3, 4, 5, 6
    let mut a = Matrix::new(2, 3);
    let mut next = 1.0;
    for i in 0..a.rows {
        for j in 0..a.cols {
            a[(i, j)] = next;
            next += 1.0;
        }
    }

    let x = [1.0, 2.0, 3.0];
    match multiply(&a, &x) {
        Ok(y) => println!("y = {:?}", y),
        Err(e) => println!("Error: {}", e),
    }

    // Wrong size: the error is returned, not thrown
    if let Err(e) = multiply(&a, &[1.0, 2.0]) {
        println!("Error: {}", e);
    }
}