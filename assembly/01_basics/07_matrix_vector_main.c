#include <stdio.h>

// Declaration: the code lives in 07_matrix_vector.s
void matrix_vector(const double* A, const double* x, double* y,
                   long rows, long cols);

int main(void) {
    // 2 x 3 matrix stored row by row: [1 2 3; 4 5 6]
    double A[] = {1.0, 2.0, 3.0,
                  4.0, 5.0, 6.0};
    double x[] = {1.0, 2.0, 3.0};
    double y[2];

    matrix_vector(A, x, y, 2, 3);
    printf("y = [ %g %g ]\n", y[0], y[1]);
    return 0;
}