#include <stdio.h>

// C has no templates or overloading: one function per type
int add_int(int a, int b) {
    return a + b;
}

double add_double(double a, double b) {
    return a + b;
}

// _Generic (C11) chooses the function based on the type of a + b
#define add(a, b) _Generic((a) + (b), \
    int: add_int,                     \
    double: add_double)(a, b)

int main(void) {
    printf("add_int(2, 3)        = %d\n", add_int(2, 3));
    printf("add_double(1.5, 2.2) = %.1f\n", add_double(1.5, 2.2));
    printf("add(2, 3)            = %d\n", add(2, 3));
    printf("add(2, 3.5)          = %.1f\n", add(2, 3.5));
    return 0;
}