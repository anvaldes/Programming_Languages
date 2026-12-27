# C

C examples, from the basics to a small numerical benchmark against C++, Julia and Python.
The examples mirror the ones in [`cpp/`](../cpp), so the languages can be compared side by side.

```
c/
├── 01_basics/          Core language features
├── 02_parallel/        Threads: computing pi in parallel with pthreads
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (compared with C++, Julia and Python)
```

## Requirements

- A C11 compiler: `clang` (comes with the Xcode Command Line Tools on macOS) or `gcc`.
  - macOS: `xcode-select --install`
  - Ubuntu/Debian: `sudo apt install gcc`
- The examples only use the C standard library and POSIX threads (`pthread.h`): there is nothing
  extra to install.
- Python 3 with NumPy and Matplotlib, only to draw the comparison plot in `03_linear_system`:

  ```bash
  pip install numpy matplotlib
  ```

## How to compile and run a C file

C is compiled: first you turn the source code (`.c`) into an executable, then you run that executable.

```bash
clang -std=c11 -O2 -Wall file.c -o program   # compile
./program                                    # run
```

| Flag          | Meaning                                                            |
| ------------- | ------------------------------------------------------------------ |
| `-std=c11`    | Use the C11 standard (needed for `_Generic` and `timespec_get`)    |
| `-O2`         | Turn on optimizations (important for the timing examples)          |
| `-Wall`       | Show common warnings                                               |
| `-o program`  | Name of the executable to create (default is `a.out`)              |
| `-lm`         | Link the math library (`sqrt`, `fabs`); needed with `gcc` on Linux |
| `-pthread`    | Enable POSIX threads; needed with `gcc` on Linux                   |

You can use `gcc` instead of `clang` with the same flags.

The executables are ignored by git (see `.gitignore`), so you have to compile each program before running it.

---

## 01_basics

Run these commands from inside the folder:

```bash
cd c/01_basics
```

| File                  | Topic                                                                                   | Compile and run                                                                |
| --------------------- | --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| `01_sum.c`            | One function per type, and `_Generic` (C11) to pick one automatically                   | `clang -std=c11 -Wall 01_sum.c -o sum && ./sum`                                |
| `02_for_loop.c`       | Classic `for` loops, custom steps, and computing an array's length with `sizeof`        | `clang -std=c11 -Wall 02_for_loop.c -o for_loop && ./for_loop`                 |
| `03_conditionals.c`   | `if` / `else if` / `else`, logical operators, the ternary operator, strings as `char*`  | `clang -std=c11 -Wall 03_conditionals.c -o conditionals && ./conditionals`     |
| `04_while_loop.c`     | `while`, `do-while`, `break`, and a flag to know how a loop ended                       | `clang -std=c11 -Wall 04_while_loop.c -o while_loop && ./while_loop`           |
| `05_functions.c`      | Pass by value and by pointer, `const` pointers, returning several results via pointers | `clang -std=c11 -Wall 05_functions.c -o functions && ./functions`              |
| `06_oop.c`            | `struct` plus functions, manual memory with `malloc` / `free`, error codes              | `clang -std=c11 -Wall 06_oop.c -o oop -lm && ./oop`                            |
| `07_matrix_vector.c`  | A `Matrix` struct stored in a flat array, and the product `y = A * x`                   | `clang -std=c11 -Wall 07_matrix_vector.c -o matrix_vector && ./matrix_vector`  |

Example:

```bash
$ clang -std=c11 -Wall 01_sum.c -o sum && ./sum
add_int(2, 3)        = 5
add_double(1.5, 2.2) = 3.7
add(2, 3)            = 5
add(2, 3.5)          = 5.5
```

Some differences from C++ that show up in these files:

- **No classes, templates, overloading or references.** Data goes in a `struct`, and functions
  receive a pointer to it (`vector_dot(&a, &b)`).
- **No exceptions.** Functions return an error code (`0` for success, `-1` for an error) that the
  caller has to check.
- **Memory is managed by hand.** Every `malloc` / `calloc` needs its `free`; there are no destructors.
- **Arrays do not know their own length**, so it is passed to functions as an extra argument.

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms. The sum is split among 1, 2, 4 and 8 threads created with `pthread_create`,
and each run is timed (best of 5).

```bash
cd c/02_parallel

# use -O2, otherwise the timings are not meaningful
clang -std=c11 -O2 -Wall 01_threads.c -o threads
./threads
```

On Linux with `gcc`, add `-pthread`:

```bash
gcc -std=c11 -O2 -Wall -pthread 01_threads.c -o threads
```

Each line of output shows the number of workers, the value of pi and the time taken. Compare the
times with the C++ and Python versions in [`cpp/02_parallel`](../cpp/02_parallel) and the Julia
version in [`julia/02_parallel`](../julia/02_parallel).

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix, `H(i, j) = 1 / (i + j + 1)`,
and `b = H * [1, 1, ..., 1]`, so the exact solution is all ones. The Hilbert matrix is very
ill-conditioned, so the relative error grows quickly with n.

| File           | What it does                                                         |
| -------------- | -------------------------------------------------------------------- |
| `01_hilbert.c` | Gaussian elimination with partial pivoting, matrix stored row by row |

It is the same algorithm as [`cpp/03_linear_system/01_hilbert.cpp`](../cpp/03_linear_system/01_hilbert.cpp).
Each solve is repeated 100 times, the block is timed 20 times, and the best average is kept.

### 1. Run the solver and save its output

```bash
cd c/03_linear_system
mkdir -p results
clang -std=c11 -O2 -Wall 01_hilbert.c -o hilbert -lm
./hilbert > results/c.txt
```

The output file has two header lines followed by one row per n:
`n`, `relative error`, `time (us)`. Leave out `> results/c.txt` to print the table on screen instead.

### 2. Plot the comparison with the other languages

The plot script lives in the C++ folder and reads `c/03_linear_system/results/c.txt`
together with the results of the other languages. To generate those again, see
[`cpp/README.md`](../cpp/README.md#03_linear_system),
[`rust/README.md`](../rust/README.md#03_linear_system),
[`julia/README.md`](../julia/README.md#03_linear_system),
[`scala/README.md`](../scala/README.md#03_linear_system),
[`assembly/README.md`](../assembly/README.md#03_linear_system),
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
