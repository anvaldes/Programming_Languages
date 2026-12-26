// double dot_scalar(const double* a, const double* b, long n)
// One number at a time, with a single accumulator
    .globl _dot_scalar
    .p2align 2
_dot_scalar:
    fmov    d0, xzr                 // total = 0.0
    cbz     x2, Lscalar_done
Lscalar_loop:
    ldr     d1, [x0], #8
    ldr     d2, [x1], #8
    fmadd   d0, d1, d2, d0          // total += a[i] * b[i]
    subs    x2, x2, #1
    b.ne    Lscalar_loop
Lscalar_done:
    ret

// double dot_neon(const double* a, const double* b, long n)
// NEON: each register holds 2 doubles, and 4 accumulators work at once,
// so 8 products are computed per loop iteration
    .globl _dot_neon
    .p2align 2
_dot_neon:
    movi    v0.2d, #0               // four accumulators, two lanes each
    movi    v1.2d, #0
    movi    v2.2d, #0
    movi    v3.2d, #0
    lsr     x3, x2, #3              // x3 = n / 8: number of full blocks
    cbz     x3, Lneon_reduce
Lneon_loop:
    ldp     q4, q5, [x0], #32       // 4 doubles from a
    ldp     q6, q7, [x0], #32       // 4 more from a
    ldp     q16, q17, [x1], #32     // 4 doubles from b
    ldp     q18, q19, [x1], #32     // 4 more from b
    fmla    v0.2d, v4.2d, v16.2d    // v0 += v4 * v16, two products at once
    fmla    v1.2d, v5.2d, v17.2d
    fmla    v2.2d, v6.2d, v18.2d
    fmla    v3.2d, v7.2d, v19.2d
    subs    x3, x3, #1
    b.ne    Lneon_loop
Lneon_reduce:
    fadd    v0.2d, v0.2d, v1.2d     // combine the four accumulators
    fadd    v2.2d, v2.2d, v3.2d
    fadd    v0.2d, v0.2d, v2.2d
    faddp   d0, v0.2d               // add the two lanes into d0
    ands    x2, x2, #7              // leftover elements: n % 8
    b.eq    Lneon_done
Lneon_tail:
    ldr     d1, [x0], #8            // finish one by one
    ldr     d2, [x1], #8
    fmadd   d0, d1, d2, d0
    subs    x2, x2, #1
    b.ne    Lneon_tail
Lneon_done:
    ret