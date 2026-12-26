// int sign(double x): returns 1, -1 or 0
// Same as: if (x > 0) return 1; else if (x < 0) return -1; else return 0;
    .globl _sign
    .p2align 2
_sign:
    fcmp    d0, #0.0            // compare x with 0.0
    b.gt    Lpositive           // if x > 0, jump
    b.mi    Lnegative           // if x < 0, jump (mi: "minus")
    mov     w0, #0              // else: return 0
    ret
Lpositive:
    mov     w0, #1
    ret
Lnegative:
    mov     w0, #-1
    ret

// int is_even_and_greater(long n, long limit)
// Same as: return (n % 2 == 0) && (n > limit);
    .globl _is_even_and_greater
    .p2align 2
_is_even_and_greater:
    tst     x0, #1              // check the last bit: 1 means odd
    b.ne    Lfalse              // odd: stop here, like && does
    cmp     x0, x1              // compare n with limit
    b.le    Lfalse              // n <= limit: false
    mov     w0, #1              // both conditions hold: return 1
    ret
Lfalse:
    mov     w0, #0
    ret

// long max_long(long a, long b)
// Same as: return (a > b) ? a : b;   (no jumps at all)
    .globl _max_long
    .p2align 2
_max_long:
    cmp     x0, x1              // compare a with b
    csel    x0, x0, x1, gt      // x0 = (a > b) ? a : b
    ret