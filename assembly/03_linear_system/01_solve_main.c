#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define MAX_N 100

// Declaration: the code lives in 01_solve.s
int solve(double* A, double* b, double* x, long n);

double now(void) {
    struct timespec ts;
    timespec_get(&ts, TIME_UTC);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

// H(i, j) = 1 / (i + j + 1), stored row by row
void hilbert(double* H, size_t n) {
    for (size_t i = 0; i < n; ++i) {
        for (size_t j = 0; j < n; ++j) {
            H[i * n + j] = 1.0 / (i + j + 1);
        }
    }
}

// y = A * x
void multiply(const double* A, const double* x, double* y, size_t n) {
    for (size_t i = 0; i < n; ++i) {
        double total = 0.0;
        for (size_t j = 0; j < n; ++j) {
            total += A[i * n + j] * x[j];
        }
        y[i] = total;
    }
}

// ||x - x_true|| / ||x_true||
double relative_error(const double* x, const double* x_true, size_t n) {
    double difference = 0.0;
    double reference = 0.0;
    for (size_t i = 0; i < n; ++i) {
        difference += (x[i] - x_true[i]) * (x[i] - x_true[i]);
        reference += x_true[i] * x_true[i];
    }
    return sqrt(difference / reference);
}

int main(void) {
    double* H = malloc(MAX_N * MAX_N * sizeof(double));
    double* work_A = malloc(MAX_N * MAX_N * sizeof(double));
    double* b = malloc(MAX_N * sizeof(double));
    double* work_b = malloc(MAX_N * sizeof(double));
    double* x = malloc(MAX_N * sizeof(double));
    double* x_true = malloc(MAX_N * sizeof(double));
    if (!H || !work_A || !b || !work_b || !x || !x_true) {
        fprintf(stderr, "out of memory\n");
        return 1;
    }

    printf("Assembly (Gaussian elimination)\n");
    printf(" n   relative error   time (us)\n");

    for (size_t n = 1; n <= MAX_N; ++n) {
        hilbert(H, n);
        for (size_t i = 0; i < n; ++i) {
            x_true[i] = 1.0;
        }
        multiply(H, x_true, b, n);

        // Best of 20 blocks, each with fresh copies because solve overwrites them
        double best = 1e30;
        for (int block = 0; block < 20; ++block) {
            double start = now();
            for (int r = 0; r < 100; ++r) {
                memcpy(work_A, H, n * n * sizeof(double));
                memcpy(work_b, b, n * sizeof(double));
                if (solve(work_A, work_b, x, (long)n) != 0) {
                    fprintf(stderr, "matrix is singular\n");
                    return 1;
                }
            }
            double elapsed = (now() - start) / 100 * 1e6;
            if (elapsed < best) best = elapsed;
        }

        printf("%2zu%17.2e%12.3f\n", n, relative_error(x, x_true, n), best);
    }

    free(H);
    free(work_A);
    free(b);
    free(work_b);
    free(x);
    free(x_true);
    return 0;
}