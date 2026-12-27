// if / else if / else
function sign(x) {
  if (x > 0) {
    return "positive";
  } else if (x < 0) {
    return "negative";
  } else {
    return "zero";
  }
}

console.log(" 3.5 is", sign(3.5));
console.log("-2.0 is", sign(-2.0));
console.log(" 0.0 is", sign(0.0));

// Logical operators: && (and), || (or), ! (not)
const n = 12;
if (n % 2 === 0 && n > 10) {
  console.log(n, "is even and greater than 10");
}

// Ternary operator: condition ? value_if_true : value_if_false
const parity = n % 2 === 0 ? "even" : "odd";
console.log(n, "is", parity);

// switch: each case needs break, or it falls into the next one
for (const day of ["Saturday", "Monday"]) {
  let kind;
  switch (day) {
    case "Saturday":
    case "Sunday":
      kind = "a weekend day";
      break;
    default:
      kind = "a weekday";
  }
  console.log(day, "is", kind);
}

// == converts types before comparing; === does not
console.log('0 == "0":  ', 0 == "0");
console.log('0 === "0": ', 0 === "0");

// Truthy and falsy: 0, "", null, undefined and NaN count as false
for (const value of [0, "", "text", 42, null]) {
  console.log(JSON.stringify(value), "is", value ? "truthy" : "falsy");
}

// ??: use a default only when the value is null or undefined
const settings = { size: 0 };
console.log("size ?? 10 =", settings.size ?? 10);
console.log("size || 10 =", settings.size || 10);