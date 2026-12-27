import java.util.Arrays;
import java.util.Locale;
import java.util.Random;

class MatrixVector {

    // All rows stored one after another in a single array
    static class Matrix {
        final int rows;
        final int cols;
        private final double[] data;

        Matrix(int rows, int cols) {
            this.rows = rows;
            this.cols = cols;
            this.data = new double[rows * cols];   // Java fills it with zeros
        }

        double get(int i, int j) {
            return data[i * cols + j];
        }

        void set(int i, int j, double value) {
            data[i * cols + j] = value;
        }
    }

    // y = A * x with the flat matrix
    static double[] multiply(Matrix a, double[] x) {
        if (a.cols != x.length) {
            throw new IllegalArgumentException("columns of A must match the length of x");
        }
        double[] y = new double[a.rows];
        for (int i = 0; i < a.rows; i++) {
            double total = 0.0;
            for (int j = 0; j < a.cols; j++) {
                total += a.get(i, j) * x[j];
            }
            y[i] = total;
        }
        return y;
    }

    // Same operation with double[][]: an array of separate row arrays
    static double[] multiplyNested(double[][] a, double[] x) {
        double[] y = new double[a.length];
        for (int i = 0; i < a.length; i++) {
            double[] row = a[i];
            double total = 0.0;
            for (int j = 0; j < row.length; j++) {
                total += row[j] * x[j];
            }
            y[i] = total;
        }
        return y;
    }

    // Best of 5 runs, in milliseconds
    static double bestTime(Runnable task) {
        double best = Double.MAX_VALUE;
        for (int r = 0; r < 5; r++) {
            long start = System.nanoTime();
            task.run();
            best = Math.min(best, (System.nanoTime() - start) / 1e6);
        }
        return best;
    }

    public static void main(String[] args) {
        // Fill A with 1, 2, 3, 4, 5, 6
        Matrix a = new Matrix(2, 3);
        double next = 1.0;
        for (int i = 0; i < a.rows; i++) {
            for (int j = 0; j < a.cols; j++) {
                a.set(i, j, next);
                next += 1.0;
            }
        }
        double[] x = {1.0, 2.0, 3.0};
        System.out.println("flat:   " + Arrays.toString(multiply(a, x)));

        double[][] nested = {{1.0, 2.0, 3.0}, {4.0, 5.0, 6.0}};
        System.out.println("nested: " + Arrays.toString(multiplyNested(nested, x)));

        // Timing with a large matrix
        int n = 4000;
        Random random = new Random(42);
        Matrix big = new Matrix(n, n);
        double[][] bigNested = new double[n][n];
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                double value = random.nextDouble();
                big.set(i, j, value);
                bigNested[i][j] = value;
            }
        }
        double[] z = new double[n];
        Arrays.fill(z, 1.0);

        // Warm-up: lets the JVM compile both methods before measuring
        for (int r = 0; r < 3; r++) {
            multiply(big, z);
            multiplyNested(bigNested, z);
        }

        double tFlat = bestTime(() -> multiply(big, z));
        double tNested = bestTime(() -> multiplyNested(bigNested, z));
        System.out.printf(Locale.US, "%nn = %d%n", n);
        System.out.printf(Locale.US, "flat array:   %8.2f ms%n", tFlat);
        System.out.printf(Locale.US, "double[][]:   %8.2f ms%n", tNested);
    }
}