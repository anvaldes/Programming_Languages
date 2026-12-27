import java.util.Locale;

class Hilbert {

    static final int MAX_N = 100;

    // H(i, j) = 1 / (i + j + 1), stored row by row
    static void hilbert(double[] h, int n) {
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                h[i * n + j] = 1.0 / (i + j + 1);
            }
        }
    }

    // y = A * x
    static void multiply(double[] a, double[] x, double[] y, int n) {
        for (int i = 0; i < n; i++) {
            double total = 0.0;
            for (int j = 0; j < n; j++) {
                total += a[i * n + j] * x[j];
            }
            y[i] = total;
        }
    }

    // Gaussian elimination with partial pivoting. A and b are overwritten.
    static void solve(double[] a, double[] b, double[] x, int n) {
        // Step 1: make A upper triangular
        for (int k = 0; k < n; k++) {
            // Use the largest value in column k as pivot
            int pivot = k;
            for (int i = k + 1; i < n; i++) {
                if (Math.abs(a[i * n + k]) > Math.abs(a[pivot * n + k])) {
                    pivot = i;
                }
            }
            if (a[pivot * n + k] == 0.0) {
                throw new ArithmeticException("matrix is singular");
            }

            // Swap rows k and pivot
            if (pivot != k) {
                for (int j = 0; j < n; j++) {
                    double temp = a[k * n + j];
                    a[k * n + j] = a[pivot * n + j];
                    a[pivot * n + j] = temp;
                }
                double temp = b[k];
                b[k] = b[pivot];
                b[pivot] = temp;
            }

            // Create zeros below the pivot
            for (int i = k + 1; i < n; i++) {
                double factor = a[i * n + k] / a[k * n + k];
                for (int j = k; j < n; j++) {
                    a[i * n + j] -= factor * a[k * n + j];
                }
                b[i] -= factor * b[k];
            }
        }

        // Step 2: back substitution, from the last row to the first
        for (int i = n - 1; i >= 0; i--) {
            double total = b[i];
            for (int j = i + 1; j < n; j++) {
                total -= a[i * n + j] * x[j];
            }
            x[i] = total / a[i * n + i];
        }
    }

    // ||x - x_true|| / ||x_true||
    static double relativeError(double[] x, double[] xTrue, int n) {
        double difference = 0.0;
        double reference = 0.0;
        for (int i = 0; i < n; i++) {
            difference += (x[i] - xTrue[i]) * (x[i] - xTrue[i]);
            reference += xTrue[i] * xTrue[i];
        }
        return Math.sqrt(difference / reference);
    }

    public static void main(String[] args) {
        // Reserve memory once for the largest size
        double[] h = new double[MAX_N * MAX_N];
        double[] workA = new double[MAX_N * MAX_N];
        double[] b = new double[MAX_N];
        double[] workB = new double[MAX_N];
        double[] x = new double[MAX_N];
        double[] xTrue = new double[MAX_N];
        java.util.Arrays.fill(xTrue, 1.0);

        // Warm-up: lets the JVM compile solve before measuring
        for (int n = 1; n <= MAX_N; n++) {
            hilbert(h, n);
            multiply(h, xTrue, b, n);
            for (int r = 0; r < 50; r++) {
                System.arraycopy(h, 0, workA, 0, n * n);
                System.arraycopy(b, 0, workB, 0, n);
                solve(workA, workB, x, n);
            }
        }

        System.out.println("Java (Gaussian elimination)");
        System.out.println(" n   relative error   time (us)");

        for (int n = 1; n <= MAX_N; n++) {
            hilbert(h, n);
            multiply(h, xTrue, b, n);

            // Best of 20 blocks; each solve works on fresh copies
            double best = Double.MAX_VALUE;
            for (int block = 0; block < 20; block++) {
                long start = System.nanoTime();
                for (int r = 0; r < 100; r++) {
                    System.arraycopy(h, 0, workA, 0, n * n);
                    System.arraycopy(b, 0, workB, 0, n);
                    solve(workA, workB, x, n);
                }
                best = Math.min(best, (System.nanoTime() - start) / 100.0 / 1e3);
            }

            // Locale.US forces a dot as decimal separator
            System.out.println(String.format(Locale.US, "%3d%17.2e%12.3f",
                    n, relativeError(x, xTrue, n), best));
        }
    }
}