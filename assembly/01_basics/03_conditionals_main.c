#include <stdio.h>

// Declarations: the code lives in 03_conditionals.s
int sign(double x);
int is_even_and_greater(long n, long limit);
long max_long(long a, long b);

int main(void) {
    // sign returns -1, 0 or 1, so sign + 1 is a valid index: 0, 1 or 2
    const char* names[] = {"negative", "zero", "positive"};
    printf(" 3.5 is %s\n", names[sign(3.5) + 1]);
    printf("-2.0 is %s\n", names[sign(-2.0) + 1]);
    printf(" 0.0 is %s\n", names[sign(0.0) + 1]);

    printf("12 is even and greater than 10: %d\n", is_even_and_greater(12, 10));
    printf(" 7 is even and greater than 10: %d\n", is_even_and_greater(7, 10));

    printf("max(4, 9) = %ld\n", max_long(4, 9));
    return 0;
}