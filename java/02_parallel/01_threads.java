import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.stream.LongStream;

class Threads {

    // Adds the terms from start to end (end not included)
    static double partialSum(long start, long end, double h) {
        double total = 0.0;
        for (long i = start; i < end; i++) {
            double x = (i + 0.5) * h;
            total += 4.0 / (1.0 + x * x);
        }
        return total * h;
    }

    // 1) Explicit threads: a pool with exactly numWorkers threads
    static double computePi(long n, int numWorkers) throws Exception {
        double h = 1.0 / n;
        try (ExecutorService pool = Executors.newFixedThreadPool(numWorkers)) {
            List<Future<Double>> futures = new ArrayList<>();
            for (int w = 0; w < numWorkers; w++) {
                long start = n * w / numWorkers;
                long end = n * (w + 1) / numWorkers;
                futures.add(pool.submit(() -> partialSum(start, end, h)));
            }
            // get() waits for each task and gives back its result
            double pi = 0.0;
            for (Future<Double> future : futures) {
                pi += future.get();
            }
            return pi;
        }
    }

    // 2) Parallel stream: Java splits the work by itself
    static double computePiStream(long n) {
        double h = 1.0 / n;
        return LongStream.range(0, n)
                .parallel()
                .mapToDouble(i -> {
                    double x = (i + 0.5) * h;
                    return 4.0 / (1.0 + x * x);
                })
                .sum() * h;
    }

    public static void main(String[] args) throws Exception {
        long n = 50_000_000L;
        System.out.printf("Java, n = %d, processors: %d%n",
                n, Runtime.getRuntime().availableProcessors());

        for (int numWorkers : new int[] {1, 2, 4, 8}) {
            computePi(1_000_000L, numWorkers);   // warm-up for the JIT

            double pi = 0.0;
            double best = Double.MAX_VALUE;
            for (int r = 0; r < 5; r++) {
                long start = System.nanoTime();
                pi = computePi(n, numWorkers);
                best = Math.min(best, (System.nanoTime() - start) / 1e9);
            }
            System.out.printf(Locale.US, "workers: %d    pi: %.8f  time: %.4f s%n",
                    numWorkers, pi, best);
        }

        computePiStream(1_000_000L);   // warm-up
        double pi = 0.0;
        double best = Double.MAX_VALUE;
        for (int r = 0; r < 5; r++) {
            long start = System.nanoTime();
            pi = computePiStream(n);
            best = Math.min(best, (System.nanoTime() - start) / 1e9);
        }
        System.out.printf(Locale.US, "parallel stream: pi: %.8f  time: %.4f s%n", pi, best);
    }
}