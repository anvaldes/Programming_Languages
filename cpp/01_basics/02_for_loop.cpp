#include <iostream>
#include <vector>

int main() {
    // Classic for: start; condition; step
    std::cout << "Counting: ";
    for (int i = 0; i < 5; ++i) {
        std::cout << i << ' ';
    }
    std::cout << '\n';

    // Custom step: count down by 2
    std::cout << "Countdown: ";
    for (int i = 10; i > 0; i -= 2) {
        std::cout << i << ' ';
    }
    std::cout << '\n';

    // Range-based for: visit each element directly
    std::vector<double> values = {1.5, 2.5, 3.0};
    double total = 0.0;
    for (double value : values) {
        total += value;
    }
    std::cout << "Total: " << total << '\n';
}