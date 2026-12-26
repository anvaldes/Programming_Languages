// void matrix_vector(const double* A, const double* x, double* y,
//                    long rows, long cols)
// Computes y = A * x, with A stored row by row
//   x0 = A, x1 = x, x2 = y, x3 = rows, x4 = cols
    .globl _matrix_vector
    .p2align 2
_matrix_vector:
    cbz     x3, Lmv_done            // no rows: nothing to do
Lrow_loop:
    fmov    d0, xzr                 // total = 0.0
    mov     x5, x1                  // x5 walks through x from the start
    mov     x6, x4                  // x6 = columns left in this row
    cbz     x6, Lrow_store
Lcol_loop:
    ldr     d1, [x0], #8            // d1 = next element of A
    ldr     d2, [x5], #8            // d2 = next element of x
    fmadd   d0, d1, d2, d0          // total += d1 * d2
    subs    x6, x6, #1
    b.ne    Lcol_loop
Lrow_store:
    str     d0, [x2], #8            // y[i] = total, then move to y[i + 1]
    subs    x3, x3, #1              // one row less
    b.ne    Lrow_loop
Lmv_done:
    ret