#include <cmath>
#include <iostream>
#include <stdexcept>
#include <vector>

class Vector {
public:
    // Constructor: runs when an object is created
    Vector(const std::vector<double>& values) : data_(values) {}

    // Methods marked const do not modify the object
    std::size_t size() const {
        return data_.size();
    }

    double dot(const Vector& other) const {
        check_same_size(other);
        double total = 0.0;
        for (std::size_t i = 0; i < size(); ++i) {
            total += data_[i] * other.data_[i];
        }
        return total;
    }

    double norm() const {
        return std::sqrt(dot(*this));
    }

    // Not const: this method modifies the object
    void scale(double factor) {
        for (double& value : data_) {
            value *= factor;
        }
    }

    // Operator overloading: defines what a + b means
    Vector operator+(const Vector& other) const {
        check_same_size(other);
        Vector result = *this;
        for (std::size_t i = 0; i < size(); ++i) {
            result.data_[i] += other.data_[i];
        }
        return result;
    }

    void print() const {
        std::cout << "[ ";
        for (double value : data_) {
            std::cout << value << ' ';
        }
        std::cout << "]\n";
    }

private:
    // Only the class itself can access this section
    std::vector<double> data_;

    void check_same_size(const Vector& other) const {
        if (size() != other.size()) {
            throw std::invalid_argument("vectors must have the same size");
        }
    }
};

int main() {
    Vector a({3.0, 4.0});
    Vector b({1.0, 2.0});

    Vector c = a + b;
    c.print();

    std::cout << "a . b = " << a.dot(b) << '\n';
    std::cout << "norm of a = " << a.norm() << '\n';

    a.scale(2.0);
    a.print();

    // Errors can be caught, like try/except in Python
    try {
        Vector d({1.0, 2.0, 3.0});
        a + d;
    } catch (const std::invalid_argument& error) {
        std::cout << "Error: " << error.what() << '\n';
    }
}