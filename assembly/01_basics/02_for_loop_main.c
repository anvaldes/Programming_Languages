#include <stdio.h>

// Declarations: the code lives in 02_for_loop.s
long sum_range(long start, long end);
double sum_array(const double* values, long n);

int main(void) {
    printf("sum_range(0, 5) = %ld\n", sum_range(0, 5));
    printf("sum_range(5, 5) = %ld\n", sum_range(5, 5));

    double values[] = {1.5, 2.5, 3.0};
    printf("sum_array       = %.1f\n", sum_array(values, 3));
    return 0;
}