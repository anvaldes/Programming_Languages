// Memory layout of the Vector struct (see the C file):
//   offset 0: double* data
//   offset 8: long    size

// double vector_dot(const Vector* a, const Vector* b)
// Returns NaN if the sizes differ
    .globl _vector_dot
    .p2align 2
_vector_dot:
    ldr     x2, [x0, #8]        // x2 = a->size
    ldr     x3, [x1, #8]        // x3 = b->size
    cmp     x2, x3
    b.ne    Ldot_error
    ldr     x0, [x0]            // x0 = a->data
    ldr     x1, [x1]            // x1 = b->data
    fmov    d0, xzr             // total = 0.0
    cbz     x2, Ldot_done
Ldot_loop:
    ldr     d1, [x0], #8        // d1 = *a_data++
    ldr     d2, [x1], #8        // d2 = *b_data++
    fmadd   d0, d1, d2, d0      // total = d1 * d2 + total, in one step
    subs    x2, x2, #1
    b.ne    Ldot_loop
Ldot_done:
    ret
Ldot_error:
    fmov    d0, xzr
    fdiv    d0, d0, d0          // 0.0 / 0.0 = NaN, our error signal
    ret

// void vector_scale(Vector* v, double factor)
    .globl _vector_scale
    .p2align 2
_vector_scale:
    ldr     x1, [x0, #8]        // x1 = v->size
    ldr     x0, [x0]            // x0 = v->data
    cbz     x1, Lscale_done
Lscale_loop:
    ldr     d1, [x0]            // d1 = *data
    fmul    d1, d1, d0          // d1 *= factor
    str     d1, [x0], #8        // *data = d1, then data++
    subs    x1, x1, #1
    b.ne    Lscale_loop
Lscale_done:
    ret

// Memory layout of the Shape struct:
//   offset 0:  const ShapeVTable* vtable   (table of functions)
//   offset 8:  double a                    (radius, or width)
//   offset 16: double b                    (unused, or height)

// double circle_area(const Shape* s)
    .globl _circle_area
    .p2align 2
_circle_area:
    ldr     d0, [x0, #8]        // d0 = radius
    fmul    d0, d0, d0          // radius^2
    ldr     d1, Lpi             // d1 = pi, read from the constant below
    fmul    d0, d0, d1
    ret

    .p2align 3
Lpi:
    .double 3.141592653589793

// double rectangle_area(const Shape* s)
    .globl _rectangle_area
    .p2align 2
_rectangle_area:
    ldp     d0, d1, [x0, #8]    // d0 = width, d1 = height
    fmul    d0, d0, d1
    ret

// double shape_area(const Shape* s): dynamic dispatch, like a virtual method
    .globl _shape_area
    .p2align 2
_shape_area:
    ldr     x1, [x0]            // x1 = s->vtable
    ldr     x1, [x1]            // x1 = s->vtable->area (first entry)
    br      x1                  // jump to circle_area or rectangle_area