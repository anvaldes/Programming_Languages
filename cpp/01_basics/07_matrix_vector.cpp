#include <iostream>
#include <stdexcept>
#include <vector>

class Matrix {
public:
    // Creates a rows x cols matrix filled with zeros
    Matrix(std::size_t rows, std::size_t cols)
        : rows_(rows), cols_(cols), data_(rows * cols, 0.0) {}

    std::size_t rows() const { return rows_; }
    std::size_t cols() const { return cols_; }

    // Write access: A(i, j) = 5.0
    double& operator()(std::size_t i, std::size_t j) {
        return data_[i * cols_ + j];
    }

    // Read-only access, used when the matrix is const
    double operator()(std::size_t i, std::size_t j) const {
        return data_[i * cols_ + j];
    }

private:
    std::size_t rows_;
    std::size_t cols_;
    std::vector<double> data_;  // all rows stored one after another
};

// Computes y = A * x
std::vector<double> multiply(const Matrix& A, const std::vector<double>& x) {
    if (A.cols() != x.size()) {
        throw std::invalid_argument("A.cols() must match x.size()");
    }

    std::vector<double> y(A.rows(), 0.0);
    for (std::size_t i = 0; i < A.rows(); ++i) {
        // y[i] is the dot product of row i and x
        for (std::size_t j = 0; j < A.cols(); ++j) {
            y[i] += A(i, j) * x[j];
        }
    }
    return y;
}

int main() {
    // Fill A with 1, 2, 3, 4, 5, 6
    Matrix A(2, 3);
    double next = 1.0;
    for (std::size_t i = 0; i < A.rows(); ++i) {
        for (std::size_t j = 0; j < A.cols(); ++j) {
            A(i, j) = next;
            next += 1.0;
        }
    }

    std::vector<double> x = {1.0, 2.0, 3.0};
    std::vector<double> y = multiply(A, x);

    std::cout << "y = [ ";
    for (double value : y) {
        std::cout << value << ' ';
    }
    std::cout << "]\n";
}