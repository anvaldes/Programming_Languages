class MyVector {
  // # makes the field truly private: it cannot be read from outside
  #data;

  constructor(values) {
    this.#data = [...values];   // own copy of the array
  }

  // Getter: read like a property, without parentheses
  get size() {
    return this.#data.length;
  }

  #checkSameSize(other) {
    if (this.size !== other.size) {
      throw new RangeError("vectors must have the same size");
    }
  }

  dot(other) {
    this.#checkSameSize(other);
    return this.#data.reduce((sum, v, i) => sum + v * other.#data[i], 0);
  }

  norm() {
    return Math.sqrt(this.dot(this));
  }

  // Returns a new vector, the original does not change
  scale(factor) {
    return new MyVector(this.#data.map((v) => factor * v));
  }

  // No operator overloading: a + b is written a.add(b)
  add(other) {
    this.#checkSameSize(other);
    return new MyVector(this.#data.map((v, i) => v + other.#data[i]));
  }

  toString() {
    return `MyVector[${this.#data.join(", ")}]`;
  }
}

class Shape {
  area() {
    throw new Error(`${this.constructor.name} must define area()`);
  }

  describe() {
    return `${this.constructor.name} area: ${this.area().toFixed(2)}`;
  }
}

// extends: Circle inherits describe from Shape
class Circle extends Shape {
  constructor(radius) {
    super();   // must call the parent constructor before using this
    this.radius = radius;
  }

  area() {
    return Math.PI * this.radius ** 2;
  }
}

class Rectangle extends Shape {
  constructor(width, height) {
    super();
    this.width = width;
    this.height = height;
  }

  area() {
    return this.width * this.height;
  }
}

const a = new MyVector([3, 4]);
const b = new MyVector([1, 2]);

console.log(`a + b = ${a.add(b)}`);
console.log("a . b =", a.dot(b));
console.log("norm of a =", a.norm());
console.log(`scaled = ${a.scale(2)}, a is still ${a}`);
console.log("a.size =", a.size);

for (const shape of [new Circle(1), new Rectangle(2, 3)]) {
  console.log(shape.describe());
}
console.log("Circle is a Shape:", new Circle(1) instanceof Shape);

// Errors can be caught, like try/except in Python
try {
  a.add(new MyVector([1, 2, 3]));
} catch (error) {
  console.log("Error:", error.message);
}