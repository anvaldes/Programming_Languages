#include <pthread.h>
#include <stdio.h>
#include <time.h>

#define MAX_WORKERS 8

// Everything one thread needs, plus a slot for its result
typedef struct {
    size_t start;
    size_t end;
    double h;
    double result;
} Task;

// pthreads requires this signature: receive and return a void*
void* partial_sum(void* arg) {
    Task* task = arg;
    double total = 0.0;
    for (size_t i = task->start; i < task->end; ++i) {
        double x = (i + 0.5) * task->h;
        total += 4.0 / (1.0 + x * x);
    }
    task->result = total * task->h;
    return NULL;
}

// Approximates pi by splitting the sum among several threads
double compute_pi(size_t n, size_t num_workers) {
    double h = 1.0 / n;
    Task tasks[MAX_WORKERS];
    pthread_t threads[MAX_WORKERS];

    for (size_t w = 0; w < num_workers; ++w) {
        tasks[w] = (Task){n * w / num_workers, n * (w + 1) / num_workers, h, 0.0};
        pthread_create(&threads[w], NULL, partial_sum, &tasks[w]);
    }

    double pi = 0.0;
    for (size_t w = 0; w < num_workers; ++w) {
        pthread_join(threads[w], NULL);
        pi += tasks[w].result;
    }
    return pi;
}

// Current time in seconds
double now(void) {
    struct timespec ts;
    timespec_get(&ts, TIME_UTC);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

int main(void) {
    const size_t n = 50000000;
    const size_t workers[] = {1, 2, 4, 8};
    printf("C, n = %zu\n", n);

    for (size_t k = 0; k < 4; ++k) {
        double pi = 0.0;
        double best = 1e9;

        // Repeat and keep the best time to reduce noise
        for (int repeat = 0; repeat < 5; ++repeat) {
            double start = now();
            pi = compute_pi(n, workers[k]);
            double seconds = now() - start;
            if (seconds < best) best = seconds;
        }

        printf("workers: %zu  pi: %.8f  time: %.4f s\n", workers[k], pi, best);
    }
    return 0;
}