// while: repeat as long as the condition is true
let n = 3;
let line = "";
while (n > 0) {
  line += n + " ";
  n--;
}
console.log(line + "liftoff!");

// do-while: the body always runs at least once
let count = 10;
do {
  console.log("count =", count);
  count++;
} while (count < 10);

// No while-else: return -1 when the value is not found
function findIndex(values, wanted) {
  let i = 0;
  while (i < values.length) {
    if (values[i] === wanted) {
      return i;
    }
    i++;
  }
  return -1;
}

const values = [4, 8, 15, 16];
for (const wanted of [15, 99]) {
  const position = findIndex(values, wanted);
  if (position === -1) {
    console.log(wanted, "not found");
  } else {
    console.log(wanted, "found at index", position);
  }
}

// Built-in alternatives
console.log("values.indexOf(15) =", values.indexOf(15));
console.log("values.find(v => v > 8) =", values.find((v) => v > 8));
console.log("values.includes(99) =", values.includes(99));