#include <chrono>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <utility>
#include <vector>

using Vector = std::vector<double>;
using Matrix = std::vector<std::vector<double>>;

// H(i, j) = 1 / (i + j + 1)
Matrix hilbert(std::size_t n) {
    Matrix H(n, Vector(n));
    for (std::size_t i = 0; i < n; ++i) {
        for (std::size_t j = 0; j < n; ++j) {
            H[i][j] = 1.0 / (i + j + 1);
        }
    }
    return H;
}

Vector multiply(const Matrix& A, const Vector& x) {
    Vector y(A.size(), 0.0);
    for (std::size_t i = 0; i < A.size(); ++i) {
        for (std::size_t j = 0; j < x.size(); ++j) {
            y[i] += A[i][j] * x[j];
        }
    }
    return y;
}

// Gaussian elimination with partial pivoting.
// A and b are passed by value on purpose: the function modifies its own copies.
Vector solve(Matrix A, Vector b) {
    const std::size_t n = A.size();

    // Step 1: make A upper triangular
    for (std::size_t k = 0; k < n; ++k) {
        // Use the largest value in column k as pivot
        std::size_t pivot = k;
        for (std::size_t i = k + 1; i < n; ++i) {
            if (std::abs(A[i][k]) > std::abs(A[pivot][k])) {
                pivot = i;
            }
        }
        if (A[pivot][k] == 0.0) {
            throw std::runtime_error("matrix is singular");
        }
        std::swap(A[k], A[pivot]);
        std::swap(b[k], b[pivot]);

        // Create zeros below the pivot
        for (std::size_t i = k + 1; i < n; ++i) {
            double factor = A[i][k] / A[k][k];
            for (std::size_t j = k; j < n; ++j) {
                A[i][j] -= factor * A[k][j];
            }
            b[i] -= factor * b[k];
        }
    }

    // Step 2: back substitution, from the last row to the first
    Vector x(n);
    for (std::size_t i = n; i-- > 0;) {
        double total = b[i];
        for (std::size_t j = i + 1; j < n; ++j) {
            total -= A[i][j] * x[j];
        }
        x[i] = total / A[i][i];
    }
    return x;
}

// ||x - x_true|| / ||x_true||
double relative_error(const Vector& x, const Vector& x_true) {
    double difference = 0.0;
    double reference = 0.0;
    for (std::size_t i = 0; i < x.size(); ++i) {
        difference += (x[i] - x_true[i]) * (x[i] - x_true[i]);
        reference += x_true[i] * x_true[i];
    }
    return std::sqrt(difference / reference);
}

int main() {
    const int repeats = 100;
    std::cout << "C++ (Gaussian elimination)\n"
              << " n   relative error   time (us)\n";

    for (std::size_t n = 1; n <= 100; ++n) {
        Matrix A = hilbert(n);
        Vector x_true(n, 1.0);
        Vector b = multiply(A, x_true);

        // One solve is too fast to measure, so we average many
        Vector x;
        auto start = std::chrono::steady_clock::now();
        for (int r = 0; r < repeats; ++r) {
            x = solve(A, b);
        }
        auto end = std::chrono::steady_clock::now();
        double time =
            std::chrono::duration<double, std::micro>(end - start).count() / repeats;

        std::cout << std::setw(2) << n
                  << std::scientific << std::setprecision(2)
                  << std::setw(17) << relative_error(x, x_true)
                  << std::fixed << std::setprecision(3)
                  << std::setw(12) << time << '\n';
    }
}