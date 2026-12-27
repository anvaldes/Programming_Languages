import java.util.Arrays;
import java.util.List;
import java.util.Locale;

class Oop {

    static class MyVector {
        // private: only this class can see it. final: it cannot be reassigned
        private final double[] data;

        // Constructor: same name as the class, no return type
        MyVector(double... values) {
            this.data = values.clone();   // own copy, so outside code cannot change it
        }

        int size() {
            return data.length;
        }

        private void checkSameSize(MyVector other) {
            if (size() != other.size()) {
                throw new IllegalArgumentException("vectors must have the same size");
            }
        }

        double dot(MyVector other) {
            checkSameSize(other);
            double total = 0.0;
            for (int i = 0; i < data.length; i++) {
                total += data[i] * other.data[i];
            }
            return total;
        }

        double norm() {
            return Math.sqrt(dot(this));
        }

        // Returns a new vector, the original does not change
        MyVector scale(double factor) {
            double[] result = new double[data.length];
            for (int i = 0; i < data.length; i++) {
                result[i] = factor * data[i];
            }
            return new MyVector(result);
        }

        // Java has no operator overloading: a + b is written a.add(b)
        MyVector add(MyVector other) {
            checkSameSize(other);
            double[] result = new double[data.length];
            for (int i = 0; i < data.length; i++) {
                result[i] = data[i] + other.data[i];
            }
            return new MyVector(result);
        }

        // Defines how the object is printed
        @Override
        public String toString() {
            return "MyVector" + Arrays.toString(data);
        }
    }

    // sealed: only the listed types can implement Shape
    sealed interface Shape permits Circle, Rectangle {
        double area();
    }

    // record: a class that only holds data, with equals and toString built in
    record Circle(double radius) implements Shape {
        public double area() {
            return Math.PI * radius * radius;
        }
    }

    record Rectangle(double width, double height) implements Shape {
        public double area() {
            return width * height;
        }
    }

    // Pattern matching: the switch checks the real type and takes it apart
    static String describe(Shape shape) {
        return switch (shape) {
            case Circle c -> "circle with radius " + c.radius();
            case Rectangle r when r.width() == r.height() -> "square with side " + r.width();
            case Rectangle r -> "rectangle " + r.width() + " x " + r.height();
        };
    }

    public static void main(String[] args) {
        MyVector a = new MyVector(3.0, 4.0);
        MyVector b = new MyVector(1.0, 2.0);

        System.out.println("a + b = " + a.add(b));
        System.out.println("a . b = " + a.dot(b));
        System.out.println("norm of a = " + a.norm());

        MyVector scaled = a.scale(2.0);
        System.out.println("scaled = " + scaled + ", a is still " + a);

        List<Shape> shapes = List.of(
            new Circle(1.0), new Rectangle(2.0, 3.0), new Rectangle(2.0, 2.0));
        for (Shape shape : shapes) {
            System.out.printf(Locale.US, "%s: area %.2f%n", describe(shape), shape.area());
        }

        Circle c1 = new Circle(1.0);
        Circle c2 = new Circle(1.0);
        System.out.println(c1 + " equals " + c2 + ": " + c1.equals(c2));

        // Errors are exceptions, like in C++ and Python
        try {
            a.add(new MyVector(1.0, 2.0, 3.0));
        } catch (IllegalArgumentException e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}