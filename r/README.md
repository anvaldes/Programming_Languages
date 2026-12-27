# R

R examples, from the basics to a small numerical benchmark against the other languages in this
repository.

```
r/
├── 01_basics/          Core language features
├── 02_parallel/        Vectorization and processes: computing pi in parallel
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (own solver vs solve)
```

## Requirements

- R 4.1 or newer (the examples were tested with version 4.6.2). Version 4.1 introduced the short
  syntax for functions, `\(x)`, used in `05_functions.R`.
  - macOS: `brew install r`
  - Ubuntu/Debian: `sudo apt install r-base`

  Then check the installation with `Rscript --version`.
- The examples only use packages that come with R, such as `parallel`: there is nothing extra to install.
- Python 3 with NumPy and Matplotlib, only to plot the comparison:

  ```bash
  pip install numpy matplotlib
  ```

## How to run an R file

R is interpreted: there is no separate compile step, you run the source file (`.R`) directly.

```bash
Rscript file.R
```

You can also open R in the folder and type `source("file.R")`.

| Option      | Meaning                                                             |
| ----------- | ------------------------------------------------------------------- |
| `-e "code"` | Run a piece of code instead of a file                               |
| `--vanilla` | Start clean: ignore saved sessions and personal configuration files |

---

## 01_basics

Run these commands from inside the folder:

```bash
cd r/01_basics
```

| File                 | Topic                                                                                          | Run                          |
| -------------------- | ---------------------------------------------------------------------------------------------- | ---------------------------- |
| `01_sum.R`           | Functions without types, checking types by hand, integers with `L`                             | `Rscript 01_sum.R`           |
| `02_for_loop.R`      | Ranges (`0:4`, `seq`), looping over elements, vectorized operations                            | `Rscript 02_for_loop.R`      |
| `03_conditionals.R`  | `if` / `else if` / `else`, logical operators, `switch` with text, logical indexing, `ifelse`   | `Rscript 03_conditionals.R`  |
| `04_while_loop.R`    | `while`, `repeat` with `break` instead of `do-while`, missing values (`NA`), `match`, `which`  | `Rscript 04_while_loop.R`    |
| `05_functions.R`     | Pass by value, returning a named list, default arguments, anonymous functions, `sapply`        | `Rscript 05_functions.R`     |
| `06_oop.R`           | S3 and S4 classes, operator overloading, generic functions, inheritance, `tryCatch`            | `Rscript 06_oop.R`           |
| `07_matrix_vector.R` | The product `y = A * x` by rows, by columns and with the built-in `%*%`, timed                 | `Rscript 07_matrix_vector.R` |

Example:

```bash
$ Rscript 01_sum.R
add_integers(2L, 3L)  = 5
add(2, 3)             = 5
add(1.5, 2.2)         = 3.7
add(c(1, 2), c(3, 4)) = 4 6
```

Some differences from C++ that show up in these files:

- **Indices start at 1**, and ranges like `1:n` include both ends. Ranges can also count down: `1:0`
  gives `1 0`, not an empty range, so `seq_len(n)` and `seq_along(x)` are safer in loops.
- **Everything is a vector.** A single number is a vector of length 1, and operations such as `x^2`
  apply to all the elements at once.
- **`*` works element by element**; the matrix product is `%*%`.
- **Vectorized code is much faster than loops.** With n = 1000 on an Apple M2,
  `07_matrix_vector.R` takes about 59 ms with loops and about 1 ms with `A %*% x` (times vary
  between runs).
- **Matrices are stored by columns**, but the cost of interpreting the loop hides the difference:
  by rows and by columns take almost the same time.
- **Variables have no declared types**, and numbers are `double` by default: `2` is not an integer,
  `2L` is.
- **Arguments are passed by value.** To change a variable, assign the result back: `a <- doubled(a)`.
- **The last expression of a function is its result**, without writing `return`.
- **There are several object systems.** In S3, a class is just a label on a list; S4 declares the
  type of each field and checks it. In both, methods belong to generic functions, not to classes:
  you write `area(shape)`, not `shape.area()`.

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms, split into 10 chunks of 5 million. It compares three ways of doing the sum:

| Version              | What it does                                                                                    |
| -------------------- | ----------------------------------------------------------------------------------------------- |
| Loop                 | One term at a time. To save time, it runs 1/100 of the terms and multiplies the time by 100     |
| Vectorized           | Each chunk is computed with whole-vector operations, in one process (best of 3)                 |
| Vectorized + workers | The chunks are split among 1, 2, 4 and 8 processes with `mclapply` (best of 3)                  |

```bash
cd r/02_parallel
Rscript 01_threads.R
```

Example on an Apple M2 (times vary between runs):

```
R, n = 50000000 , cores: 8
loop (estimated):  pi: 3.14159265  time:   2.3000 s
vectorized:        pi: 3.14159265  time:   0.2360 s
workers: 1          pi: 3.14159265  time:   0.2310 s
workers: 2          pi: 3.14159265  time:   0.1950 s
workers: 4          pi: 3.14159265  time:   0.1720 s
workers: 8          pi: 3.14159265  time:   0.1790 s
```

Vectorizing gains much more (about 10 times) than adding workers (about 1.3 times with 4, and
nothing more with 8).

Despite the name of the file, the workers are separate processes, not threads. `mclapply` creates
them by copying the current process (`fork`), which does not exist on Windows: there, the program
stops with an error when it reaches 2 workers.

Compare the times with the versions that use threads, such as [`c/02_parallel`](../c/02_parallel),
[`cpp/02_parallel`](../cpp/02_parallel) and [`fortran/02_parallel`](../fortran/02_parallel), and with
[`matlab/02_parallel`](../matlab/02_parallel), which also uses processes.

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix, `H(i, j) = 1 / (i + j - 1)`
(with indices starting at 1), and `b = H * [1, 1, ..., 1]`, so the exact solution is all ones.
The Hilbert matrix is very ill-conditioned, so the relative error grows quickly with n.

`01_hilbert.R` solves each system in two ways:

| Solver        | What it does                                                                              | Timing                          |
| ------------- | ----------------------------------------------------------------------------------------- | ------------------------------- |
| `solve_gauss` | Gaussian elimination with partial pivoting, updating a whole block of the matrix per step | Best of 5 blocks of 20 solves   |
| `solve`       | The built-in function for linear systems, which uses LAPACK                               | Best of 20 blocks of 100 solves |

Our solver is slower, so it is repeated fewer times than in most of the other languages. `solve` is
called with `tol = 0` because, by default, R stops with an error when a matrix is nearly singular,
as the Hilbert matrix soon is.

### 1. Run the solvers and save their output

Run these commands from the **root of the repository**, not from inside the folder: the program
writes to `r/03_linear_system/results/` using a path relative to the root.

```bash
mkdir -p r/03_linear_system/results
Rscript r/03_linear_system/01_hilbert.R
```

The program prints a table with both solvers on screen and overwrites these two files:

- `results/r.txt`: our own solver
- `results/r_solve.txt`: `solve`

Each file has two header lines followed by one row per n: `n`, `relative error`, `time (us)`.

In the saved results, at n = 100 `solve` is about 15 times faster than our solver (120 µs against
1794 µs). Our solver is also far slower than the same algorithm in C (83 µs), because every step is
interpreted. From n = 13 both have relative errors above 1: the problem is the matrix, not the solver.

### 2. Plot the comparison with the other languages

The plot script lives in the C++ folder and reads both R files together with the results of
the other languages. To generate those again, see
[`cpp/README.md`](../cpp/README.md#03_linear_system),
[`c/README.md`](../c/README.md#03_linear_system),
[`rust/README.md`](../rust/README.md#03_linear_system),
[`julia/README.md`](../julia/README.md#03_linear_system),
[`scala/README.md`](../scala/README.md#03_linear_system),
[`assembly/README.md`](../assembly/README.md#03_linear_system),
[`fortran/README.md`](../fortran/README.md#03_linear_system),
[`matlab/README.md`](../matlab/README.md#03_linear_system) and
[`java/README.md`](../java/README.md#03_linear_system). Then run this from the root of the
repository:

```bash
python3 cpp/03_linear_system/02_plot_results.py
```

This saves the figure to `results/hilbert_all.png`, in the root of the repository, and opens it in a
window. If the results of a language are missing, the script skips it.

![Hilbert comparison](../results/hilbert_all.png)
