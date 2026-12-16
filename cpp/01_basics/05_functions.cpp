#include <iostream>
#include <vector>

// Returns a value
double square(double x) {
    return x * x;
}

// void: does something but returns nothing
void print_vector(const std::vector<double>& values) {
    for (double value : values) {
        std::cout << value << ' ';
    }
    std::cout << '\n';
}

// Pass by value: works on a copy, the original does not change
void double_copy(double x) {
    x = 2.0 * x;
    std::cout << "inside double_copy: " << x << '\n';
}

// Pass by reference (&): works on the original variable
void double_in_place(double& x) {
    x = 2.0 * x;
}

// Const reference: no copy, and modifying it is not allowed
double mean(const std::vector<double>& values) {
    if (values.empty()) {
        return 0.0;
    }
    double total = 0.0;
    for (double value : values) {
        total += value;
    }
    return total / values.size();
}

// Default argument
double scale(double x, double factor = 10.0) {
    return factor * x;
}

int main() {
    std::cout << "square(3) = " << square(3.0) << '\n';

    double a = 5.0;
    double_copy(a);
    std::cout << "after double_copy: " << a << '\n';
    double_in_place(a);
    std::cout << "after double_in_place: " << a << '\n';

    std::vector<double> values = {1.0, 2.0, 6.0};
    print_vector(values);
    std::cout << "mean = " << mean(values) << '\n';

    std::cout << "scale(2) = " << scale(2.0) << '\n';
    std::cout << "scale(2, 3) = " << scale(2.0, 3.0) << '\n';
}