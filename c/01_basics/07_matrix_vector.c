#include <stdio.h>
#include <stdlib.h>

// All rows stored one after another in a single block of memory
typedef struct {
    size_t rows;
    size_t cols;
    double* data;
} Matrix;

// calloc reserves memory and fills it with zeros
Matrix matrix_create(size_t rows, size_t cols) {
    Matrix A;
    A.rows = rows;
    A.cols = cols;
    A.data = calloc(rows * cols, sizeof(double));
    if (A.data == NULL) {
        fprintf(stderr, "out of memory\n");
        exit(1);
    }
    return A;
}

void matrix_free(Matrix* A) {
    free(A->data);
    A->data = NULL;
}

// Returns the address of element (i, j), so it can be read or written
double* matrix_at(const Matrix* A, size_t i, size_t j) {
    return &A->data[i * A->cols + j];
}

// Computes y = A * x. Returns 0 on success, -1 if sizes do not match
int multiply(const Matrix* A, const double* x, size_t x_size, double* y) {
    if (A->cols != x_size) {
        return -1;
    }
    for (size_t i = 0; i < A->rows; ++i) {
        // y[i] is the dot product of row i and x
        double total = 0.0;
        for (size_t j = 0; j < A->cols; ++j) {
            total += *matrix_at(A, i, j) * x[j];
        }
        y[i] = total;
    }
    return 0;
}

int main(void) {
    // Fill A with 1, 2, 3, 4, 5, 6
    Matrix A = matrix_create(2, 3);
    double next = 1.0;
    for (size_t i = 0; i < A.rows; ++i) {
        for (size_t j = 0; j < A.cols; ++j) {
            *matrix_at(&A, i, j) = next;
            next += 1.0;
        }
    }

    double x[] = {1.0, 2.0, 3.0};
    double y[2];

    if (multiply(&A, x, 3, y) != 0) {
        printf("Error: A.cols must match the size of x\n");
    } else {
        printf("y = [ %g %g ]\n", y[0], y[1]);
    }

    matrix_free(&A);
    return 0;
}