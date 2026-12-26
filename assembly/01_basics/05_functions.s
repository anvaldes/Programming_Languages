// double square(double x)
    .globl _square
    .p2align 2
_square:
    fmul    d0, d0, d0          // d0 = x * x
    ret

// double sum_of_squares(double a, double b)
// Calls square twice, so it must protect its own data first
    .globl _sum_of_squares
    .p2align 2
_sum_of_squares:
    stp     x29, x30, [sp, #-32]!   // reserve 32 bytes on the stack and save
    mov     x29, sp                 // the frame pointer and return address
    stp     d8, d9, [sp, #16]       // save d8 and d9 for whoever called us

    fmov    d9, d1                  // keep b safe: square may overwrite d1
    bl      _square                 // d0 = a * a
    fmov    d8, d0                  // keep a * a safe
    fmov    d0, d9
    bl      _square                 // d0 = b * b
    fadd    d0, d8, d0              // d0 = a * a + b * b

    ldp     d8, d9, [sp, #16]       // restore everything in reverse order
    ldp     x29, x30, [sp], #32
    ret

// void double_in_place(double* x)
// The argument is an address: read from it, then write back
    .globl _double_in_place
    .p2align 2
_double_in_place:
    ldr     d0, [x0]            // d0 = *x
    fadd    d0, d0, d0          // d0 = 2 * d0
    str     d0, [x0]            // *x = d0
    ret

// double mean(const double* values, long n)
    .globl _mean
    .p2align 2
_mean:
    fmov    d0, xzr             // total = 0.0
    cbz     x1, Lmean_done      // if n == 0, return 0.0
    mov     x2, x1              // counter, so n stays available for the division
Lmean_loop:
    ldr     d1, [x0], #8        // d1 = *values++
    fadd    d0, d0, d1
    subs    x2, x2, #1
    b.ne    Lmean_loop
    scvtf   d1, x1              // convert n from integer to double
    fdiv    d0, d0, d1          // total / n
Lmean_done:
    ret

// long factorial(long n): recursive, calls itself
    .globl _factorial
    .p2align 2
_factorial:
    cmp     x0, #1
    b.gt    Lrecurse
    mov     x0, #1              // base case: factorial(0) = factorial(1) = 1
    ret
Lrecurse:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    str     x19, [sp, #16]      // save x19 for whoever called us
    mov     x19, x0             // keep n safe across the call
    sub     x0, x0, #1
    bl      _factorial          // x0 = factorial(n - 1)
    mul     x0, x19, x0         // x0 = n * factorial(n - 1)
    ldr     x19, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret