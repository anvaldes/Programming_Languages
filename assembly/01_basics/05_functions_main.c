#include <stdio.h>

// Declarations: the code lives in 05_functions.s
double square(double x);
double sum_of_squares(double a, double b);
void double_in_place(double* x);
double mean(const double* values, long n);
long factorial(long n);

int main(void) {
    printf("square(3) = %g\n", square(3.0));
    printf("sum_of_squares(3, 4) = %g\n", sum_of_squares(3.0, 4.0));

    double a = 5.0;
    double_in_place(&a);
    printf("after double_in_place: %g\n", a);

    double values[] = {1.0, 2.0, 6.0};
    printf("mean = %g\n", mean(values, 3));

    printf("factorial(5)  = %ld\n", factorial(5));
    printf("factorial(20) = %ld\n", factorial(20));
    return 0;
}