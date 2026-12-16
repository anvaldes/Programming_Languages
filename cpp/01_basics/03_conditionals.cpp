#include <iostream>
#include <string>

// Returns the sign of a number as text
std::string sign(double x) {
    if (x > 0) {
        return "positive";
    } else if (x < 0) {
        return "negative";
    } else {
        return "zero";
    }
}

int main() {
    // if / else if / else
    std::cout << " 3.5 is " << sign(3.5) << '\n';
    std::cout << "-2.0 is " << sign(-2.0) << '\n';
    std::cout << " 0.0 is " << sign(0.0) << '\n';

    // Logical operators: && (and), || (or), ! (not)
    int n = 12;
    if (n % 2 == 0 && n > 10) {
        std::cout << n << " is even and greater than 10\n";
    }

    // Ternary operator: condition ? value_if_true : value_if_false
    std::string parity = (n % 2 == 0) ? "even" : "odd";
    std::cout << n << " is " << parity << '\n';
}