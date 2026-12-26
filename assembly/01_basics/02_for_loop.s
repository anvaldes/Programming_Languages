// long sum_range(long start, long end)
// Same as: for (long i = start; i < end; ++i) total += i;
    .globl _sum_range
    .p2align 2
_sum_range:
    mov     x2, #0              // total = 0
    cmp     x0, x1              // compare i (x0) with end (x1)
    b.ge    Lrange_done         // if i >= end, skip the loop
Lrange_loop:
    add     x2, x2, x0          // total += i
    add     x0, x0, #1          // ++i
    cmp     x0, x1              // compare i with end again
    b.lt    Lrange_loop         // if i < end, jump back
Lrange_done:
    mov     x0, x2              // the result must be in x0
    ret

// double sum_array(const double* values, long n)
// Same as: for (long i = 0; i < n; ++i) total += values[i];
    .globl _sum_array
    .p2align 2
_sum_array:
    fmov    d0, xzr             // total = 0.0
    cbz     x1, Larray_done     // if n == 0, return right away
Larray_loop:
    ldr     d1, [x0], #8        // d1 = *values, then values += 8 bytes
    fadd    d0, d0, d1          // total += d1
    subs    x1, x1, #1          // n -= 1, and remember if it reached 0
    b.ne    Larray_loop         // if n != 0, jump back
Larray_done:
    ret                         // the result is already in d0