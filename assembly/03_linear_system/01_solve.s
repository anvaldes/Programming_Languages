// int solve(double* A, double* b, double* x, long n)
// Gaussian elimination with partial pivoting, A stored row by row.
// A and b are overwritten. Returns 0 on success, -1 if A is singular.
//   x0 = A, x1 = b, x2 = x, x3 = n
//   x4 = k, x5 = pivot, x6 = i, x7 = j or counter, x8 = bytes per row
    .globl _solve
    .p2align 2
_solve:
    lsl     x8, x3, #3                  // bytes per row = n * 8
    mov     x4, #0                      // k = 0

// ---------- Step 1: make A upper triangular ----------
Lk_loop:
    cmp     x4, x3
    b.ge    Lback_start

    // Find the pivot: the largest |A[i][k]| for i >= k
    mov     x5, x4                      // pivot = k
    madd    x9, x4, x8, x0              // x9 = &A[k][0]
    ldr     d0, [x9, x4, lsl #3]
    fabs    d0, d0                      // best = |A[k][k]|
    add     x6, x4, #1                  // i = k + 1
Lpivot_loop:
    cmp     x6, x3
    b.ge    Lpivot_done
    madd    x9, x6, x8, x0              // x9 = &A[i][0]
    ldr     d1, [x9, x4, lsl #3]
    fabs    d1, d1                      // |A[i][k]|
    fcmp    d1, d0
    b.le    Lpivot_next
    fmov    d0, d1                      // new best
    mov     x5, x6                      // pivot = i
Lpivot_next:
    add     x6, x6, #1
    b       Lpivot_loop
Lpivot_done:
    fcmp    d0, #0.0
    b.eq    Lsingular

    // Swap rows k and pivot, in A and in b
    cmp     x5, x4
    b.eq    Leliminate
    madd    x9, x4, x8, x0              // x9  = &A[k][0]
    madd    x10, x5, x8, x0             // x10 = &A[pivot][0]
    mov     x7, x3                      // n elements to swap
Lswap_loop:
    ldr     d1, [x9]
    ldr     d2, [x10]
    str     d2, [x9], #8
    str     d1, [x10], #8
    subs    x7, x7, #1
    b.ne    Lswap_loop
    ldr     d1, [x1, x4, lsl #3]
    ldr     d2, [x1, x5, lsl #3]
    str     d2, [x1, x4, lsl #3]
    str     d1, [x1, x5, lsl #3]

    // Create zeros below the pivot
Leliminate:
    madd    x9, x4, x8, x0              // x9 = &A[k][0]
    ldr     d3, [x9, x4, lsl #3]        // d3 = A[k][k]
    ldr     d4, [x1, x4, lsl #3]        // d4 = b[k]
    add     x6, x4, #1                  // i = k + 1
Li_loop:
    cmp     x6, x3
    b.ge    Lk_next
    madd    x10, x6, x8, x0             // x10 = &A[i][0]
    ldr     d5, [x10, x4, lsl #3]
    fdiv    d5, d5, d3                  // factor = A[i][k] / A[k][k]
    add     x11, x9, x4, lsl #3         // x11 = &A[k][k]
    add     x12, x10, x4, lsl #3        // x12 = &A[i][k]
    sub     x7, x3, x4                  // n - k elements in this row
Lj_loop:
    ldr     d1, [x11], #8               // A[k][j]
    ldr     d2, [x12]                   // A[i][j]
    fmsub   d2, d5, d1, d2              // A[i][j] - factor * A[k][j]
    str     d2, [x12], #8
    subs    x7, x7, #1
    b.ne    Lj_loop
    ldr     d1, [x1, x6, lsl #3]
    fmsub   d1, d5, d4, d1              // b[i] - factor * b[k]
    str     d1, [x1, x6, lsl #3]
    add     x6, x6, #1
    b       Li_loop
Lk_next:
    add     x4, x4, #1
    b       Lk_loop

// ---------- Step 2: back substitution ----------
Lback_start:
    sub     x6, x3, #1                  // i = n - 1
Lback_loop:
    cmp     x6, #0
    b.lt    Ldone
    madd    x10, x6, x8, x0             // x10 = &A[i][0]
    ldr     d0, [x1, x6, lsl #3]        // total = b[i]
    add     x7, x6, #1                  // j = i + 1
Lback_j:
    cmp     x7, x3
    b.ge    Lback_divide
    ldr     d1, [x10, x7, lsl #3]       // A[i][j]
    ldr     d2, [x2, x7, lsl #3]        // x[j]
    fmsub   d0, d1, d2, d0              // total -= A[i][j] * x[j]
    add     x7, x7, #1
    b       Lback_j
Lback_divide:
    ldr     d1, [x10, x6, lsl #3]       // A[i][i]
    fdiv    d0, d0, d1
    str     d0, [x2, x6, lsl #3]        // x[i] = total / A[i][i]
    sub     x6, x6, #1
    b       Lback_loop

Ldone:
    mov     w0, #0
    ret
Lsingular:
    mov     w0, #-1
    ret