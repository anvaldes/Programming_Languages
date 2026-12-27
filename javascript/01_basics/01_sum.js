// Regular function
function add(a, b) {
  return a + b;
}

// Arrow function: a shorter way to write the same thing
const addArrow = (a, b) => a + b;

console.log("add(2, 3)      =", add(2, 3));
console.log("add(1.5, 2.2)  =", add(1.5, 2.2));
console.log("add(2, 3.5)    =", add(2, 3.5));
console.log("addArrow(2, 3) =", addArrow(2, 3));

// Types are not checked: "+" joins text if one value is a string
console.log('add("2", 3)    =', add("2", 3));