import java.util.Arrays;
import java.util.function.DoubleUnaryOperator;

class Functions {

    static double square(double x) {
        return x * x;
    }

    static double mean(double[] values) {
        if (values.length == 0) {
            return 0.0;
        }
        double total = 0.0;
        for (double value : values) {
            total += value;
        }
        return total / values.length;
    }

    // Primitives are copied: changing x does not change the original
    static void doubleCopy(double x) {
        x = 2 * x;
        System.out.println("inside doubleCopy: " + x);
    }

    // The reference is copied, but it still points to the same array
    static void doubleInPlace(double[] values) {
        for (int i = 0; i < values.length; i++) {
            values[i] *= 2;
        }
    }

    // Reassigning the parameter only changes the local copy of the reference
    static void replace(double[] values) {
        values = new double[] {0.0, 0.0, 0.0};
    }

    // A record: a small class that only holds data
    record MinMax(double lowest, double highest) {}

    static MinMax minMax(double[] values) {
        double lowest = values[0];
        double highest = values[0];
        for (double value : values) {
            lowest = Math.min(lowest, value);
            highest = Math.max(highest, value);
        }
        return new MinMax(lowest, highest);
    }

    // No default arguments: overloading is used instead
    static double scaled(double x) {
        return scaled(x, 10.0);
    }

    static double scaled(double x, double factor) {
        return factor * x;
    }

    // Receives a function as argument
    static double applyTwice(DoubleUnaryOperator f, double x) {
        return f.applyAsDouble(f.applyAsDouble(x));
    }

    // Varargs: accepts any number of arguments
    static double sumAll(double... numbers) {
        double total = 0.0;
        for (double number : numbers) {
            total += number;
        }
        return total;
    }

    public static void main(String[] args) {
        System.out.println("square(3) = " + square(3));

        double a = 5.0;
        doubleCopy(a);
        System.out.println("after doubleCopy: " + a);

        double[] values = {1.0, 2.0, 6.0};
        System.out.println("mean = " + mean(values));

        MinMax result = minMax(values);
        System.out.println("lowest: " + result.lowest() + ", highest: " + result.highest());

        doubleInPlace(values);
        System.out.println("after doubleInPlace: " + Arrays.toString(values));
        replace(values);
        System.out.println("after replace: " + Arrays.toString(values));

        System.out.println("scaled(2) = " + scaled(2));
        System.out.println("scaled(2, 3) = " + scaled(2, 3));

        // Lambdas and method references
        DoubleUnaryOperator plusOne = x -> x + 1;
        System.out.println("plusOne(4) = " + plusOne.applyAsDouble(4));
        System.out.println("applyTwice(square, 3) = " + applyTwice(Functions::square, 3));
        System.out.println("sumAll(1, 2, 3, 4) = " + sumAll(1, 2, 3, 4));
    }
}