#include <math.h>
#include <stdio.h>

typedef struct {
    double* data;
    long size;
} Vector;

double vector_dot(const Vector* a, const Vector* b);
void vector_scale(Vector* v, double factor);

// A shape stores a pointer to a table of functions, like C++ does internally
typedef struct Shape Shape;

typedef struct {
    double (*area)(const Shape*);
    const char* name;
} ShapeVTable;

struct Shape {
    const ShapeVTable* vtable;
    double a;
    double b;
};

double circle_area(const Shape* s);
double rectangle_area(const Shape* s);
double shape_area(const Shape* s);

int main(void) {
    double a_data[] = {3.0, 4.0};
    double b_data[] = {1.0, 2.0};
    double d_data[] = {1.0, 2.0, 3.0};
    Vector a = {a_data, 2};
    Vector b = {b_data, 2};
    Vector d = {d_data, 3};

    printf("a . b = %g\n", vector_dot(&a, &b));
    vector_scale(&a, 2.0);
    printf("a after scale = [%g, %g]\n", a.data[0], a.data[1]);

    if (isnan(vector_dot(&a, &d))) {
        printf("Error: vectors must have the same size\n");
    }

    const ShapeVTable circle_table = {circle_area, "Circle"};
    const ShapeVTable rectangle_table = {rectangle_area, "Rectangle"};
    Shape shapes[] = {
        {&circle_table, 1.0, 0.0},
        {&rectangle_table, 2.0, 3.0},
    };

    for (int i = 0; i < 2; ++i) {
        printf("%s area: %.2f\n", shapes[i].vtable->name, shape_area(&shapes[i]));
    }
    return 0;
}