#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// A struct only groups data: functions that use it are written separately
typedef struct {
    double* data;
    size_t size;
} Vector;

// "Constructor": reserves memory and copies the values
Vector vector_create(const double* values, size_t size) {
    Vector v;
    v.data = malloc(size * sizeof(double));
    if (v.data == NULL) {
        fprintf(stderr, "out of memory\n");
        exit(1);
    }
    memcpy(v.data, values, size * sizeof(double));
    v.size = size;
    return v;
}

// "Destructor": C never frees memory automatically
void vector_free(Vector* v) {
    free(v->data);
    v->data = NULL;
    v->size = 0;
}

// Returns NAN (not a number) if the sizes differ
double vector_dot(const Vector* a, const Vector* b) {
    if (a->size != b->size) {
        return NAN;
    }
    double total = 0.0;
    for (size_t i = 0; i < a->size; ++i) {
        total += a->data[i] * b->data[i];
    }
    return total;
}

double vector_norm(const Vector* v) {
    return sqrt(vector_dot(v, v));
}

void vector_scale(Vector* v, double factor) {
    for (size_t i = 0; i < v->size; ++i) {
        v->data[i] *= factor;
    }
}

// C has no exceptions: return 0 on success and -1 on error
int vector_add(const Vector* a, const Vector* b, Vector* result) {
    if (a->size != b->size) {
        return -1;
    }
    *result = vector_create(a->data, a->size);
    for (size_t i = 0; i < a->size; ++i) {
        result->data[i] += b->data[i];
    }
    return 0;
}

void vector_print(const Vector* v) {
    printf("[ ");
    for (size_t i = 0; i < v->size; ++i) {
        printf("%g ", v->data[i]);
    }
    printf("]\n");
}

int main(void) {
    double a_values[] = {3.0, 4.0};
    double b_values[] = {1.0, 2.0};
    Vector a = vector_create(a_values, 2);
    Vector b = vector_create(b_values, 2);

    Vector c;
    if (vector_add(&a, &b, &c) == 0) {
        vector_print(&c);
        vector_free(&c);
    }

    printf("a . b = %g\n", vector_dot(&a, &b));
    printf("norm of a = %g\n", vector_norm(&a));

    vector_scale(&a, 2.0);
    vector_print(&a);

    // Errors are detected by checking the returned code
    double d_values[] = {1.0, 2.0, 3.0};
    Vector d = vector_create(d_values, 3);
    Vector e;
    if (vector_add(&a, &d, &e) != 0) {
        printf("Error: vectors must have the same size\n");
    }

    // Every vector_create needs its vector_free
    vector_free(&a);
    vector_free(&b);
    vector_free(&d);
    return 0;
}