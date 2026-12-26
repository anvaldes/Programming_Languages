// int add_integers(int a, int b)
// Arguments arrive in w0 and w1; the result is returned in w0
    .globl _add_integers
    .p2align 2
_add_integers:
    add     w0, w0, w1      // w0 = w0 + w1
    ret                     // return to the caller

// double add_doubles(double a, double b)
// Decimal numbers use different registers: d0 and d1
    .globl _add_doubles
    .p2align 2
_add_doubles:
    fadd    d0, d0, d1      // d0 = d0 + d1
    ret