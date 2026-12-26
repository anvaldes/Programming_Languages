#include <stdio.h>

// Declarations: the code lives in 01_sum.s
int add_integers(int a, int b);
double add_doubles(double a, double b);

int main(void) {
    printf("add_integers(2, 3)    = %d\n", add_integers(2, 3));
    printf("add_doubles(1.5, 2.2) = %.1f\n", add_doubles(1.5, 2.2));
    return 0;
}