#include <stdio.h>
#include <time.h>

// Declarations: the code lives in 01_simd_dot.s
double dot_scalar(const double* a, const double* b, long n);
double dot_neon(const double* a, const double* b, long n);

// Plain C version, for comparison
double dot_c(const double* a, const double* b, long n) {
    double total = 0.0;
    for (long i = 0; i < n; ++i) {
        total += a[i] * b[i];
    }
    return total;
}

typedef double (*DotFunction)(const double*, const double*, long);

double now(void) {
    struct timespec ts;
    timespec_get(&ts, TIME_UTC);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

// Best time of 5 blocks, in nanoseconds per call
double best_time(DotFunction dot, const double* a, const double* b, long n,
                 double* result) {
    const int repeats = 20000;
    double best = 1e30;
    for (int block = 0; block < 5; ++block) {
        double sum = 0.0;
        double start = now();
        for (int r = 0; r < repeats; ++r) {
            sum += dot(a, b, n);
        }
        double elapsed = (now() - start) / repeats * 1e9;
        if (elapsed < best) best = elapsed;
        *result = sum / repeats;
    }
    return best;
}

int main(void) {
    // Small enough to stay in the fastest cache memory
    enum { N = 4096 };
    static double a[N], b[N];
    for (long i = 0; i < N; ++i) {
        a[i] = 1.0 / (i + 1);
        b[i] = 1.0 / (i + 2);
    }

    const char* names[] = {"Assembly scalar", "C (-O2)", "Assembly NEON"};
    DotFunction functions[] = {dot_scalar, dot_c, dot_neon};

    printf("n = %d\n", N);
    printf("%-16s %10s %9s   %s\n", "version", "time (ns)", "speedup", "result");

    double base = 0.0;
    for (int k = 0; k < 3; ++k) {
        double result;
        double t = best_time(functions[k], a, b, N, &result);
        if (k == 0) base = t;
        printf("%-16s %10.1f %8.2fx   %.17g\n", names[k], t, base / t, result);
    }
    return 0;
}