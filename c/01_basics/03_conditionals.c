#include <stdbool.h>
#include <stdio.h>

// C has no string type: text is a pointer to its first character
const char* sign(double x) {
    if (x > 0) {
        return "positive";
    } else if (x < 0) {
        return "negative";
    } else {
        return "zero";
    }
}

int main(void) {
    // if / else if / else
    printf(" 3.5 is %s\n", sign(3.5));
    printf("-2.0 is %s\n", sign(-2.0));
    printf(" 0.0 is %s\n", sign(0.0));

    // Logical operators: && (and), || (or), ! (not)
    int n = 12;
    bool is_even = (n % 2 == 0);
    if (is_even && n > 10) {
        printf("%d is even and greater than 10\n", n);
    }

    // Ternary operator: condition ? value_if_true : value_if_false
    const char* parity = is_even ? "even" : "odd";
    printf("%d is %s\n", n, parity);

    // Any number works as a condition: 0 is false, anything else is true
    int items = 0;
    if (!items) {
        printf("no items\n");
    }

    return 0;
}