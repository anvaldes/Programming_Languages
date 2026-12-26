#include <stdio.h>

// Declarations: the code lives in 04_while_loop.s
long while_count(long count, long limit);
long do_while_count(long count, long limit);
long find_index(const long* values, long n, long target);
long collatz_steps(long n);

int main(void) {
    printf("while_count(10, 10)    = %ld\n", while_count(10, 10));
    printf("do_while_count(10, 10) = %ld\n", do_while_count(10, 10));

    long values[] = {4, 8, 15, 16};
    printf("find_index(15) = %ld\n", find_index(values, 4, 15));
    printf("find_index(99) = %ld\n", find_index(values, 4, 99));

    printf("collatz_steps(6)  = %ld\n", collatz_steps(6));
    printf("collatz_steps(27) = %ld\n", collatz_steps(27));
    return 0;
}