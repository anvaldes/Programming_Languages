# Assembly

ARM64 (AArch64) assembly examples for Apple Silicon, from the basics to a small numerical benchmark
against C, C++, Rust, Julia, Scala and Python. They follow the same topics as the ones in
[`cpp/`](../cpp), so the languages can be compared side by side.

```
assembly/
├── 01_basics/          Core ideas: registers, jumps, memory, the stack
├── 02_parallel/        Data parallelism: a dot product with NEON (SIMD) instructions
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (compared with the other languages)
```

Each example has two files: the functions written in assembly (`.s`), and a small C program
(`_main.c`) that calls them and prints the results.

## Requirements

- A Mac with Apple Silicon (M1 or later). The code does not run natively on Intel processors, and
  it needs changes on ARM Linux, where function names have no leading underscore (`_solve` → `solve`).
- `clang`, which assembles the `.s` files and compiles the C ones. It comes with the Xcode Command
  Line Tools: `xcode-select --install`
- Python 3 with NumPy and Matplotlib, only to draw the comparison plot in `03_linear_system`:

  ```bash
  pip install numpy matplotlib
  ```

## How to compile and run an assembly file

Pass both files to `clang`: it assembles the `.s`, compiles the `.c`, and links them into one executable.

```bash
clang -O2 -Wall file_main.c file.s -o program   # assemble, compile and link
./program                                       # run
```

| Flag          | Meaning                                                                     |
| ------------- | --------------------------------------------------------------------------- |
| `-O2`         | Turn on optimizations, for the C file only: the assembly is used as written |
| `-Wall`       | Show common warnings in the C file                                          |
| `-o program`  | Name of the executable to create (default is `a.out`)                       |

The executables are ignored by git (see `.gitignore`), so you have to compile each program before running it.

## Quick reference

| Registers    | Use                                                                                      |
| ------------ | ---------------------------------------------------------------------------------------- |
| `x0` – `x7`  | Integer and pointer arguments; the result is returned in `x0`                            |
| `w0`, `w1`…  | The lower 32 bits of `x0`, `x1`…, used for `int`                                         |
| `d0` – `d7`  | `double` arguments; the result is returned in `d0`                                       |
| `v0` – `v31` | The full 128-bit registers (`d0` is the lower half of `v0`); `v0.2d` means two `double`s |
| `x19` – `x28`, `d8` – `d15` | A function that uses them must restore their original values              |
| `x29`, `x30` | Frame pointer and return address                                                         |
| `sp`         | Stack pointer, always a multiple of 16                                                   |
| `xzr`        | Always zero                                                                              |

| Instructions                     | Meaning                                                  |
| -------------------------------- | -------------------------------------------------------- |
| `ldr` / `str`                    | Read from memory / write to memory                       |
| `ldp` / `stp`                    | The same, with two registers at once                     |
| `cmp` / `fcmp`                   | Compare two integers / two decimal numbers               |
| `b`, `b.lt`, `b.ge`, `b.eq`…     | Jump always, or only if the last comparison allows it    |
| `bl` / `ret`                     | Call a function / return to the caller                   |
| `fmadd d0, d1, d2, d0`           | `d0 = d1 * d2 + d0`, in one step                         |

---

## 01_basics

Run these commands from inside the folder:

```bash
cd assembly/01_basics
```

| File                  | Topic                                                                                   | Compile and run                                                                            |
| --------------------- | --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| `01_sum.s`            | Arguments and results in registers, integers (`w0`) and decimals (`d0`)                 | `clang -Wall 01_sum_main.c 01_sum.s -o sum && ./sum`                                       |
| `02_for_loop.s`       | Loops built from a comparison and a jump, walking through an array                      | `clang -Wall 02_for_loop_main.c 02_for_loop.s -o for_loop && ./for_loop`                   |
| `03_conditionals.s`   | Conditional jumps, short-circuit `&&`, choosing a value without jumps (`csel`)          | `clang -Wall 03_conditionals_main.c 03_conditionals.s -o conditionals && ./conditionals`   |
| `04_while_loop.s`     | `while`, `do-while`, leaving a loop early, the Collatz sequence                         | `clang -Wall 04_while_loop_main.c 04_while_loop.s -o while_loop && ./while_loop`           |
| `05_functions.s`      | Calling functions, saving registers on the stack, pointers, recursion                   | `clang -Wall 05_functions_main.c 05_functions.s -o functions && ./functions`               |
| `06_oop.s`            | Reading `struct` fields by their offset, a table of functions for dynamic dispatch      | `clang -Wall 06_oop_main.c 06_oop.s -o oop && ./oop`                                       |
| `07_matrix_vector.s`  | Nested loops: the product `y = A * x`, with the matrix stored row by row                | `clang -Wall 07_matrix_vector_main.c 07_matrix_vector.s -o matrix_vector && ./matrix_vector` |

Example:

```bash
$ clang -Wall 01_sum_main.c 01_sum.s -o sum && ./sum
add_integers(2, 3)    = 5
add_doubles(1.5, 2.2) = 3.7
```

Some differences from C that show up in these files:

- **No variables or types.** There are only registers and memory; the instruction decides how the
  bits are interpreted (`add` for integers, `fadd` for decimals).
- **No `if`, `for` or `while`.** Everything is a comparison followed by a jump to a label.
- **Function calls follow a convention.** A call may overwrite most registers, so values needed
  afterwards are kept in `x19`–`x28` or `d8`–`d15`, whose old contents are first saved on the stack.
- **Addresses are computed by hand.** `values[i]` is `values + i * 8`, because a `double` takes 8 bytes.

---

## 02_parallel

Unlike the other languages, this example does not use threads. It uses **SIMD** (single instruction,
multiple data): one instruction works on several numbers at once, within a single core. It computes
the dot product of two vectors of 4096 `double`s in three ways:

| Version           | How it works                                                                          |
| ----------------- | ------------------------------------------------------------------------------------- |
| `Assembly scalar` | One product at a time                                                                 |
| `C (-O2)`         | A plain C loop, optimized by the compiler                                             |
| `Assembly NEON`   | Two `double`s per register and four accumulators: 8 products per iteration of the loop |

```bash
cd assembly/02_parallel

# use -O2, so that the C version is optimized
clang -O2 -Wall 01_simd_dot_main.c 01_simd_dot.s -o simd_dot
./simd_dot
```

Each line of output shows the time per call (best of 5 blocks), the speedup over the scalar version
and the result. Example on an Apple M2 (times vary between runs):

```
n = 4096
version           time (ns)   speedup   result
Assembly scalar      4834.6     1.00x   0.99975591896509308
C (-O2)              3568.7     1.35x   0.99975591896509308
Assembly NEON         576.1     8.39x   0.99975591896509308
```

The speedup is larger than 2x because the four accumulators are independent: the processor does not
have to wait for one addition to finish before starting the next. The sum is done in a different
order, so in general the last digits of the result may change.

For the examples with threads, see for instance [`c/02_parallel`](../c/02_parallel).

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix, `H(i, j) = 1 / (i + j + 1)`,
and `b = H * [1, 1, ..., 1]`, so the exact solution is all ones. The Hilbert matrix is very
ill-conditioned, so the relative error grows quickly with n.

| File              | What it does                                                                     |
| ----------------- | -------------------------------------------------------------------------------- |
| `01_solve.s`      | Gaussian elimination with partial pivoting, matrix stored row by row             |
| `01_solve_main.c` | Builds the matrix, calls `solve`, measures the time and computes the error       |

It is the same algorithm as [`c/03_linear_system/01_hilbert.c`](../c/03_linear_system/01_hilbert.c).
Each solve is repeated 100 times, the block is timed 20 times, and the best average is kept.

`solve` processes one number at a time, without NEON, to keep the code readable. Writing in assembly
does not make a program fast by itself: in the saved results, the optimized C version is faster.

### 1. Run the solver and save its output

```bash
cd assembly/03_linear_system
mkdir -p results
clang -O2 -Wall 01_solve_main.c 01_solve.s -o hilbert
./hilbert > results/assembly.txt
```

The output file has two header lines followed by one row per n:
`n`, `relative error`, `time (us)`. Leave out `> results/assembly.txt` to print the table on screen instead.

### 2. Plot the comparison with the other languages

The plot script lives in the C++ folder and reads `assembly/03_linear_system/results/assembly.txt`
together with the results of the other languages. To generate those again, see
[`cpp/README.md`](../cpp/README.md#03_linear_system),
[`c/README.md`](../c/README.md#03_linear_system),
[`rust/README.md`](../rust/README.md#03_linear_system),
[`julia/README.md`](../julia/README.md#03_linear_system),
[`scala/README.md`](../scala/README.md#03_linear_system),
[`fortran/README.md`](../fortran/README.md#03_linear_system),
[`matlab/README.md`](../matlab/README.md#03_linear_system),
[`r/README.md`](../r/README.md#03_linear_system) and
[`java/README.md`](../java/README.md#03_linear_system). Then run this from the root of the
repository:

```bash
python3 cpp/03_linear_system/02_plot_results.py
```

This saves the figure to `results/hilbert_all.png`, in the root of the repository, and opens it in a
window. If the results of a language are missing, the script skips it.

![Hilbert comparison](../results/hilbert_all.png)
