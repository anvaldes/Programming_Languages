#include <chrono>
#include <iomanip>
#include <iostream>
#include <thread>
#include <vector>

// Adds the terms from start to end (end not included)
void partial_sum(std::size_t start, std::size_t end, double h, double& result) {
    double total = 0.0;
    for (std::size_t i = start; i < end; ++i) {
        double x = (i + 0.5) * h;
        total += 4.0 / (1.0 + x * x);
    }
    result = total * h;
}

// Approximates pi by splitting the sum among several threads
double compute_pi(std::size_t n, std::size_t num_workers) {
    double h = 1.0 / n;
    std::vector<double> results(num_workers, 0.0);
    std::vector<std::thread> threads;

    for (std::size_t w = 0; w < num_workers; ++w) {
        std::size_t start = n * w / num_workers;
        std::size_t end = n * (w + 1) / num_workers;
        threads.emplace_back(partial_sum, start, end, h, std::ref(results[w]));
    }
    for (std::thread& thread : threads) {
        thread.join();
    }

    double pi = 0.0;
    for (double result : results) {
        pi += result;
    }
    return pi;
}

int main() {
    const std::size_t n = 50000000;
    std::cout << "C++, n = " << n << '\n' << std::fixed;

    for (std::size_t num_workers : {1, 2, 4, 8}) {
        auto start = std::chrono::steady_clock::now();
        double pi = compute_pi(n, num_workers);
        auto end = std::chrono::steady_clock::now();
        double seconds = std::chrono::duration<double>(end - start).count();

        std::cout << "workers: " << num_workers
                  << "  pi: " << std::setprecision(8) << pi
                  << "  time: " << std::setprecision(4) << seconds << " s\n";
    }
}