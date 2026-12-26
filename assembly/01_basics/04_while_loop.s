// long while_count(long count, long limit)
// Same as: while (count < limit) { ++count; ++iterations; }
    .globl _while_count
    .p2align 2
_while_count:
    mov     x2, #0              // iterations = 0
Lwhile_check:
    cmp     x0, x1              // condition is checked BEFORE the body
    b.ge    Lwhile_done
    add     x0, x0, #1          // ++count
    add     x2, x2, #1          // ++iterations
    b       Lwhile_check        // always jump back to the check
Lwhile_done:
    mov     x0, x2
    ret

// long do_while_count(long count, long limit)
// Same as: do { ++count; ++iterations; } while (count < limit);
    .globl _do_while_count
    .p2align 2
_do_while_count:
    mov     x2, #0              // iterations = 0
Ldo_body:
    add     x0, x0, #1          // the body runs first
    add     x2, x2, #1
    cmp     x0, x1              // condition is checked AFTER the body
    b.lt    Ldo_body
    mov     x0, x2
    ret

// long find_index(const long* values, long n, long target)
// Returns the index of target, or -1 if it is not found
    .globl _find_index
    .p2align 2
_find_index:
    mov     x3, #0                  // i = 0
Lfind_loop:
    cmp     x3, x1                  // while (i < n)
    b.ge    Lnot_found
    ldr     x4, [x0, x3, lsl #3]    // x4 = values[i]: address = values + i * 8
    cmp     x4, x2
    b.eq    Lfound                  // found: leave the loop, like break
    add     x3, x3, #1              // ++i
    b       Lfind_loop
Lfound:
    mov     x0, x3                  // return i
    ret
Lnot_found:
    mov     x0, #-1                 // return -1
    ret

// long collatz_steps(long n)
// while (n > 1) { n = even ? n / 2 : 3n + 1; ++steps; }
    .globl _collatz_steps
    .p2align 2
_collatz_steps:
    mov     x1, #0                  // steps = 0
Lcollatz_check:
    cmp     x0, #1                  // while (n > 1)
    b.le    Lcollatz_done
    tst     x0, #1                  // odd or even?
    b.ne    Lodd
    lsr     x0, x0, #1              // even: n = n / 2, shifting one bit right
    b       Lnext
Lodd:
    add     x2, x0, x0, lsl #1      // x2 = n + 2n = 3n
    add     x0, x2, #1              // n = 3n + 1
Lnext:
    add     x1, x1, #1              // ++steps
    b       Lcollatz_check
Lcollatz_done:
    mov     x0, x1
    ret