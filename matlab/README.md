# MATLAB / Octave

MATLAB examples, from the basics to a small numerical benchmark against the other languages in this
repository. They were run with [GNU Octave](https://octave.org), a free program that is largely
compatible with MATLAB.

```
matlab/
├── 01_basics/          Core language features
├── 02_parallel/        Vectorization and processes: computing pi in parallel
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (own solver vs A \ b)
```

## Requirements

- GNU Octave (the examples were tested with version 11.3) or MATLAB.
  - macOS: `brew install octave`
  - Ubuntu/Debian: `sudo apt install octave`

  Then check the installation with `octave --version`.
- The Octave packages `struct` and `parallel`, only for `02_parallel`. Run this once:

  ```bash
  octave --eval "pkg install -forge struct"
  octave --eval "pkg install -forge parallel"
  ```

- Python 3 with NumPy and Matplotlib, only to plot the comparison:

  ```bash
  pip install numpy matplotlib
  ```

## How to run a MATLAB file

MATLAB is interpreted: there is no separate compile step, you run the source file (`.m`) directly.

```bash
octave file.m          # with Octave
matlab -batch file     # with MATLAB: the name goes without .m
```

You can also open Octave or MATLAB in the folder and type the name of the file without `.m`,
for example `ex01_sum`.

| Option          | Meaning                                                   |
| --------------- | --------------------------------------------------------- |
| `--eval "code"` | Run a piece of code instead of a file                     |
| `--persist`     | Stay in the interactive session after running the file    |
| `--gui`         | Open the graphical interface                              |

The files start with `ex` because the name of a `.m` file is also the name of its function, and names
cannot start with a number: `01_sum.m` would not be valid.

---

## 01_basics

Run these commands from inside the folder:

```bash
cd matlab/01_basics
```

| File                     | Topic                                                                                         | Run                           |
| ------------------------ | --------------------------------------------------------------------------------------------- | ----------------------------- |
| `ex01_sum.m`             | Functions without types, checking types by hand                                               | `octave ex01_sum.m`           |
| `ex02_for_loop.m`        | Ranges (`0:4`, `10:-2:1`), looping over elements, vectorized operations                       | `octave ex02_for_loop.m`      |
| `ex03_conditionals.m`    | `if` / `elseif` / `else`, logical operators, `switch` with text, logical indexing             | `octave ex03_conditionals.m`  |
| `ex04_while_loop.m`      | `while`, `break` instead of `do-while`, empty results (`[]`), `find`                          | `octave ex04_while_loop.m`    |
| `ex05_functions.m`       | Pass by value, several outputs, optional arguments with `nargin`, anonymous functions, handles | `octave ex05_functions.m`     |
| `ex06_oop.m`             | Classes, operator overloading, inheritance, polymorphism, `try` / `catch`                     | `octave ex06_oop.m`           |
| `ex07_matrix_vector.m`   | The product `y = A * x` by rows, by columns and with the built-in `*`, timed                  | `octave ex07_matrix_vector.m` |

Each class needs its own file, so `ex06_oop.m` uses four more that are not run directly:
`MyVector.m`, `Shape.m`, `Circle.m` and `Rectangle.m`.

Example:

```bash
$ octave ex01_sum.m
add_integers(2, 3) = 5
add(2, 3)          = 5
add(1.5, 2.2)      = 3.7
add([1 2], [3 4])  = [4 6]
```

Some differences from C++ that show up in these files:

- **Indices start at 1**, and ranges like `1:n` include both ends.
- **Everything is a matrix.** `A * x` is the matrix product, while `.*`, `./` and `.^` work element
  by element.
- **Loops are slow; vectorized code is fast.** With n = 1000 in Octave on an Apple M2,
  `ex07_matrix_vector.m` takes about 3 s with loops and 0.2 ms with `A * x` (times vary between runs).
- **Matrices are stored by columns**, but in Octave the cost of interpreting the loop hides the
  difference: by rows and by columns take almost the same time.
- **Variables have no declared types**, and numbers are `double` by default: `2` is not an integer,
  `int32(2)` is.
- **Arguments are passed by value.** To change a variable, assign the result back: `a = doubled(a)`.
  The same happens with the objects in `ex06_oop.m`: `a.scale(2)` returns a new one.
- **A line without `;` at the end prints its result** on screen.

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms, split into 10 chunks of 5 million. It compares three ways of doing the sum:

| Version             | What it does                                                                                 |
| ------------------- | -------------------------------------------------------------------------------------------- |
| Loop                | One term at a time. Too slow for all of them: it times 1/100 of the terms and multiplies by 100 |
| Vectorized          | Each chunk is computed with whole-vector operations, in one process (best of 3)              |
| Vectorized + workers | The chunks are split among 1, 2, 4 and 8 processes with `parcellfun` (best of 3)            |

```bash
cd matlab/02_parallel
octave ex01_threads.m
```

`partial_sum.m` contains the vectorized sum of one chunk; it is used by `ex01_threads.m` and is not
run directly.

Example with Octave on an Apple M2 (times vary between runs):

```
MATLAB/Octave, n = 50000000
loop (estimated):  pi: 3.14159265  time:  43.4812 s
vectorized:        pi: 3.14159265  time:   0.9966 s
workers: 1          pi: 3.14159265  time:   1.0160 s
workers: 2          pi: 3.14159265  time:   0.5599 s
workers: 4          pi: 3.14159265  time:   0.3896 s
workers: 8          pi: 3.14159265  time:   0.2914 s
```

Vectorizing gains much more (about 44 times) than going from 1 to 8 workers (about 3.5 times).

Despite the name of the file, the workers are separate processes, not threads. `parcellfun` belongs
to the Octave package `parallel`: without it, or in MATLAB, the program runs the first two versions,
prints how to install the package and stops.

Compare the times with the versions that use threads, such as [`c/02_parallel`](../c/02_parallel),
[`cpp/02_parallel`](../cpp/02_parallel) and [`fortran/02_parallel`](../fortran/02_parallel).

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix, `H(i, j) = 1 / (i + j - 1)`
(with indices starting at 1), and `b = H * [1, 1, ..., 1]`, so the exact solution is all ones.
The matrix is created with the built-in function `hilb(n)`. The Hilbert matrix is very
ill-conditioned, so the relative error grows quickly with n.

`ex01_hilbert.m` solves each system in two ways:

| Solver  | What it does                                                                           | Timing                       |
| ------- | -------------------------------------------------------------------------------------- | ---------------------------- |
| `solve` | Gaussian elimination with partial pivoting, updating a whole block of the matrix per step | Best of 5 blocks of 20 solves |
| `A \ b` | The built-in operator for linear systems                                               | Best of 20 blocks of 100 solves |

Our solver is slower, so it is repeated fewer times than in the other languages.

### 1. Run the solvers and save their output

Run it from inside the folder, because the program writes to `results/` using a relative path:

```bash
cd matlab/03_linear_system
mkdir -p results
octave ex01_hilbert.m
```

It takes about half a minute. The program prints a table with both solvers on screen and overwrites
these two files:

- `results/matlab.txt`: our own solver
- `results/backslash.txt`: `A \ b`

Each file has two header lines followed by one row per n: `n`, `relative error`, `time (us)`.

In the saved results, at n = 100 `A \ b` is about 27 times faster than our solver (122 µs against
3252 µs). Our solver is also far slower than the same algorithm in C (83 µs), because every step is
interpreted. From n = 13 both have relative errors above 1: the problem is the matrix, not the solver.

### 2. Plot the comparison with the other languages

The plot script lives in the C++ folder and reads both MATLAB files together with the results of
the other languages. To generate those again, see
[`cpp/README.md`](../cpp/README.md#03_linear_system),
[`c/README.md`](../c/README.md#03_linear_system),
[`rust/README.md`](../rust/README.md#03_linear_system),
[`julia/README.md`](../julia/README.md#03_linear_system),
[`scala/README.md`](../scala/README.md#03_linear_system),
[`assembly/README.md`](../assembly/README.md#03_linear_system),
[`fortran/README.md`](../fortran/README.md#03_linear_system),
[`r/README.md`](../r/README.md#03_linear_system) and
[`java/README.md`](../java/README.md#03_linear_system). Then run this from the root of the
repository:

```bash
python3 cpp/03_linear_system/02_plot_results.py
```

This saves the figure to `results/hilbert_all.png`, in the root of the repository, and opens it in a
window. If the results of a language are missing, the script skips it.

![Hilbert comparison](../results/hilbert_all.png)
