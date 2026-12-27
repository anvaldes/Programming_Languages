// Classic for: start; condition; step (same as C, C++ and Java)
let line = "Counting: ";
for (let i = 0; i < 5; i++) {
  line += i + " ";
}
console.log(line);

// Custom step: count down by 2
line = "Countdown: ";
for (let i = 10; i > 0; i -= 2) {
  line += i + " ";
}
console.log(line);

// Arrays can grow, like Python lists
const values = [1.5, 2.5, 3.0];
let total = 0;
for (let i = 0; i < values.length; i++) {
  total += values[i];
}
console.log("Total:", total);

// for...of: visit each element directly
for (const value of values) {
  console.log("value =", value);
}

// Index and value at the same time: indices start at 0
values.forEach((value, i) => console.log(`values[${i}] = ${value}`));

// Functional style: reduce combines all elements into one
console.log("Total with reduce:", values.reduce((sum, v) => sum + v, 0));

// map builds a new array: there is no built-in range, so we create one
const squares = Array.from({ length: 4 }, (_, i) => (i + 1) ** 2);
console.log("Squares:", squares);