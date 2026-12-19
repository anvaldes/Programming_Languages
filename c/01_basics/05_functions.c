#include <stdio.h>

// Returns a value
double square(double x) {
    return x * x;
}

// void: does something but returns nothing.
// Arrays are passed as a pointer, so the length must be passed too.
void print_array(const double* values, size_t length) {
    for (size_t i = 0; i < length; ++i) {
        printf("%g ", values[i]);
    }
    printf("\n");
}

// Pass by value: works on a copy, the original does not change
void double_copy(double x) {
    x = 2.0 * x;
    printf("inside double_copy: %g\n", x);
}

// Pass a pointer: the function receives the address of the original
void double_in_place(double* x) {
    *x = 2.0 * (*x);
}

// const pointer: no copy, and modifying the data is not allowed
double mean(const double* values, size_t length) {
    if (length == 0) {
        return 0.0;
    }
    double total = 0.0;
    for (size_t i = 0; i < length; ++i) {
        total += values[i];
    }
    return total / length;
}

// Returns two results through pointers
void min_max(const double* values, size_t length, double* lowest, double* highest) {
    *lowest = values[0];
    *highest = values[0];
    for (size_t i = 1; i < length; ++i) {
        if (values[i] < *lowest) *lowest = values[i];
        if (values[i] > *highest) *highest = values[i];
    }
}

int main(void) {
    printf("square(3) = %g\n", square(3.0));

    double a = 5.0;
    double_copy(a);
    printf("after double_copy: %g\n", a);
    double_in_place(&a);
    printf("after double_in_place: %g\n", a);

    double values[] = {1.0, 2.0, 6.0};
    size_t length = sizeof(values) / sizeof(values[0]);
    print_array(values, length);
    printf("mean = %g\n", mean(values, length));

    double lowest, highest;
    min_max(values, length, &lowest, &highest);
    printf("lowest: %g, highest: %g\n", lowest, highest);

    return 0;
}