#include <stdbool.h>
#include <stdio.h>

int main(void) {
    // while: repeat as long as the condition is true
    int n = 3;
    while (n > 0) {
        printf("%d ", n);
        --n;
    }
    printf("liftoff!\n");

    // do-while: the body always runs at least once
    int count = 10;
    do {
        printf("count = %d\n", count);
        ++count;
    } while (count < 10);

    // C has no while-else: use a flag to know how the loop ended
    int values[] = {4, 8, 15, 16};
    size_t length = sizeof(values) / sizeof(values[0]);
    int target = 15;
    bool found = false;
    size_t i = 0;

    while (i < length) {
        if (values[i] == target) {
            found = true;
            break;
        }
        ++i;
    }

    if (found) {
        printf("%d found at index %zu\n", target, i);
    } else {
        printf("%d not found\n", target);
    }

    return 0;
}