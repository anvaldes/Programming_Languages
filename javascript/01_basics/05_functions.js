const square = (x) => x * x;

function mean(values) {
  if (values.length === 0) {
    return 0;
  }
  return values.reduce((sum, v) => sum + v, 0) / values.length;
}

// Numbers are copied: changing x does not change the original
function doubleCopy(x) {
  x = 2 * x;
  console.log("inside doubleCopy:", x);
}

// Arrays and objects are shared: changing their contents changes the original
function doubleInPlace(values) {
  for (let i = 0; i < values.length; i++) {
    values[i] *= 2;
  }
}

// Reassigning the parameter only changes the local name
function replace(values) {
  values = [0, 0, 0];
}

// Several results: return an object and take it apart
function minMax(values) {
  return { lowest: Math.min(...values), highest: Math.max(...values) };
}

// Default argument
const scaled = (x, factor = 10) => factor * x;

// Rest parameter: any number of arguments, received as an array
const sumAll = (...numbers) => numbers.reduce((sum, v) => sum + v, 0);

// Receives a function as argument
const applyTwice = (f, x) => f(f(x));

// Closure: the inner function remembers count after makeCounter returns
function makeCounter() {
  let count = 0;
  return () => ++count;
}

console.log("square(3) =", square(3));

const a = 5;
doubleCopy(a);
console.log("after doubleCopy:", a);

const values = [1, 2, 6];
console.log("mean =", mean(values));

const { lowest, highest } = minMax(values);
console.log(`lowest: ${lowest}, highest: ${highest}`);

doubleInPlace(values);
console.log("after doubleInPlace:", values);
replace(values);
console.log("after replace:", values);

console.log("scaled(2) =", scaled(2));
console.log("scaled(2, 3) =", scaled(2, 3));
console.log("sumAll(1, 2, 3, 4) =", sumAll(1, 2, 3, 4));
console.log("applyTwice(square, 3) =", applyTwice(square, 3));
console.log("[1, 2, 3].map(square) =", [1, 2, 3].map(square));

const counter = makeCounter();
counter();
counter();
console.log("counter called 3 times:", counter());