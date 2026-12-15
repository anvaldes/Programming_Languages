#include <iostream>

// Simple version: only works with integers
int add_integers(int a, int b) {
    return a + b;
}

// Template version: works with int, double, float, etc.
template <typename T>
T add(T a, T b) {
    return a + b;
}

int main() {
    std::cout << "add_integers(2, 3) = " << add_integers(2, 3) << '\n';
    std::cout << "add(2, 3)          = " << add(2, 3) << '\n';
    std::cout << "add(1.5, 2.2)      = " << add(1.5, 2.2) << '\n';
}