#include <stdio.h>

int main(void) {
    // Classic for: start; condition; step
    printf("Counting: ");
    for (int i = 0; i < 5; ++i) {
        printf("%d ", i);
    }
    printf("\n");

    // Custom step: count down by 2
    printf("Countdown: ");
    for (int i = 10; i > 0; i -= 2) {
        printf("%d ", i);
    }
    printf("\n");

    // Arrays have a fixed size and do not know their own length
    double values[] = {1.5, 2.5, 3.0};
    size_t count = sizeof(values) / sizeof(values[0]);

    double total = 0.0;
    for (size_t i = 0; i < count; ++i) {
        total += values[i];
    }
    printf("Total: %.1f\n", total);

    return 0;
}