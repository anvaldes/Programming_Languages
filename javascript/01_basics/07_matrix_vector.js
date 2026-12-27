// All rows stored one after another in a typed array of doubles
class Matrix {
  constructor(rows, cols) {
    this.rows = rows;
    this.cols = cols;
    this.data = new Float64Array(rows * cols);   // filled with zeros
  }

  get(i, j) {
    return this.data[i * this.cols + j];
  }

  set(i, j, value) {
    this.data[i * this.cols + j] = value;
  }
}

// y = A * x with the typed array
function multiply(a, x) {
  if (a.cols !== x.length) {
    throw new RangeError("columns of A must match the length of x");
  }
  const y = new Float64Array(a.rows);
  for (let i = 0; i < a.rows; i++) {
    let total = 0;
    for (let j = 0; j < a.cols; j++) {
      total += a.get(i, j) * x[j];
    }
    y[i] = total;
  }
  return y;
}

// Same operation with a regular array of row arrays
function multiplyNested(a, x) {
  return a.map((row) => row.reduce((total, value, j) => total + value * x[j], 0));
}

// Best of 5 runs, in milliseconds
function bestTime(task) {
  let best = Infinity;
  for (let r = 0; r < 5; r++) {
    const start = performance.now();
    task();
    best = Math.min(best, performance.now() - start);
  }
  return best;
}

// Fill A with 1, 2, 3, 4, 5, 6
const a = new Matrix(2, 3);
let next = 1;
for (let i = 0; i < a.rows; i++) {
  for (let j = 0; j < a.cols; j++) {
    a.set(i, j, next++);
  }
}
const x = [1, 2, 3];
console.log("typed array:", Array.from(multiply(a, x)));
console.log("nested:     ", multiplyNested([[1, 2, 3], [4, 5, 6]], x));

// Timing with a large matrix
const n = 4000;
const big = new Matrix(n, n);
const bigNested = [];
for (let i = 0; i < n; i++) {
  const row = [];
  for (let j = 0; j < n; j++) {
    const value = Math.random();
    big.set(i, j, value);
    row.push(value);
  }
  bigNested.push(row);
}
const z = new Float64Array(n).fill(1);

// Warm-up: lets the JavaScript engine compile both functions
for (let r = 0; r < 3; r++) {
  multiply(big, z);
  multiplyNested(bigNested, z);
}

console.log(`\nn = ${n}`);
console.log(`typed array, loops: ${bestTime(() => multiply(big, z)).toFixed(2)} ms`);
console.log(`nested, map/reduce: ${bestTime(() => multiplyNested(bigNested, z)).toFixed(2)} ms`);