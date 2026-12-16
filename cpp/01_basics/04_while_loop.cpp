#include <iostream>
#include <vector>

int main() {
    // while: repeat as long as the condition is true
    int n = 3;
    while (n > 0) {
        std::cout << n << ' ';
        --n;
    }
    std::cout << "liftoff!\n";

    // do-while: the body always runs at least once
    int count = 10;
    do {
        std::cout << "count = " << count << '\n';
        ++count;
    } while (count < 10);

    // C++ has no while-else: use a flag to know how the loop ended
    std::vector<int> values = {4, 8, 15, 16};
    int target = 15;
    bool found = false;
    std::size_t i = 0;

    while (i < values.size()) {
        if (values[i] == target) {
            found = true;
            break;
        }
        ++i;
    }

    if (found) {
        std::cout << target << " found at index " << i << '\n';
    } else {
        std::cout << target << " not found\n";
    }
}