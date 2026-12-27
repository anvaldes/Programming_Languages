# Julia

Julia examples, from the basics to a small numerical benchmark against C++ and Python.
The examples mirror the ones in [`cpp/`](../cpp), so the two languages can be compared side by side.

```
julia/
├── 01_basics/          Core language features
├── 02_parallel/        Threads: computing pi in parallel
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (compared with C++ and Python)
```

## Requirements

- Julia 1.9 or newer. The recommended way to install it is `juliaup`:
  - macOS: `brew install juliaup` (or `curl -fsSL https://install.julialang.org | sh`)
  - Linux: `curl -fsSL https://install.julialang.org | sh`

  Then check the installation with `julia --version`.
- The examples only use the standard libraries `LinearAlgebra` and `Printf`, which come with Julia:
  there is nothing extra to install.
- Python 3 with NumPy and Matplotlib, only to draw the comparison plot in `03_linear_system`:

  ```bash
  pip install numpy matplotlib
  ```

## How to run a Julia file

Julia does not need a separate compile step: you run the source file (`.jl`) directly.

```bash
julia file.jl
```

Behind the scenes, Julia compiles each function to machine code the first time it is called
(just-in-time compilation). That first call is slower, so the timing examples call each function
once before measuring it.

| Option            | Meaning                                                      |
| ----------------- | ------------------------------------------------------------ |
| `-t 8`            | Start Julia with 8 threads (`-t auto` uses all CPU cores)    |
| `-O3`             | More aggressive optimizations (the default is `-O2`)         |
| `-i`              | Stay in the interactive REPL after running the file          |

---

## 01_basics

Run these commands from inside the folder:

```bash
cd julia/01_basics
```

| File                   | Topic                                                                                      | Run                         |
| ---------------------- | ------------------------------------------------------------------------------------------ | --------------------------- |
| `01_sum.jl`            | Typed and generic functions                                                                | `julia 01_sum.jl`           |
| `02_for_loop.jl`       | Ranges (`0:4`, `10:-2:1`), looping over elements, `enumerate`                              | `julia 02_for_loop.jl`      |
| `03_conditionals.jl`   | `if` / `elseif` / `else`, logical operators, chained comparisons, the ternary operator      | `julia 03_conditionals.jl`  |
| `04_while_loop.jl`     | `while`, `break`, and how to write `do-while` without that keyword                         | `julia 04_while_loop.jl`    |
| `05_functions.jl`      | Short-form functions, broadcasting with `.`, functions ending in `!`, default and keyword arguments, returning several values | `julia 05_functions.jl` |
| `06_oop.jl`            | `struct`, extending `Base` functions (`+`, `show`), multiple dispatch, exceptions           | `julia 06_oop.jl`           |
| `07_matrix_vector.jl`  | The product `y = A * x` by rows and by columns, and why column order is faster in Julia    | `julia 07_matrix_vector.jl` |

Example:

```bash
$ julia 01_sum.jl
add_integers(2, 3) = 5
add(2, 3)          = 5
add(1.5, 2.2)      = 3.7
add(2, 3.5)        = 5.5
```

Two differences from C++ that show up in these files:

- **Indices start at 1**, not 0, and ranges like `1:n` include both ends.
- **Matrices are stored by columns** (column-major), while C++ arrays are usually stored by rows.
  This is why `07_matrix_vector.jl` is faster when the inner loop goes down a column.

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms. The sum is split among 1, 2, 4 and 8 tasks created with `Threads.@spawn`,
and each run is timed (best of 5).

Julia starts with a single thread by default, so you have to ask for more with `-t`:

```bash
cd julia/02_parallel
julia -t 8 01_threads.jl
```

You can also set the number of threads with an environment variable:

```bash
JULIA_NUM_THREADS=8 julia 01_threads.jl
```

The first line of output shows how many threads are available. Each following line shows the
number of workers, the value of pi and the time taken. Compare the times with the C++ and Python
versions in [`cpp/02_parallel`](../cpp/02_parallel).

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix, `H(i, j) = 1 / (i + j - 1)`
(with indices starting at 1), and `b = H * [1, 1, ..., 1]`, so the exact solution is all ones.
The Hilbert matrix is very ill-conditioned, so the relative error grows quickly with n.

| File            | What it does                                                                    |
| --------------- | ------------------------------------------------------------------------------- |
| `01_hilbert.jl` | Gaussian elimination with partial pivoting, written column by column           |

It is the same algorithm as [`cpp/03_linear_system/01_hilbert.cpp`](../cpp/03_linear_system/01_hilbert.cpp).
Each solve is repeated 100 times, the block is timed 20 times, and the best average is kept.

### 1. Run the solver and save its output

```bash
cd julia/03_linear_system
mkdir -p results
julia 01_hilbert.jl > results/julia.txt
```

The output file has two header lines followed by one row per n:
`n`, `relative error`, `time (us)`. Leave out `> results/julia.txt` to print the table on screen instead.

### 2. Plot the comparison with the other languages

The plot script lives in the C++ folder and reads `julia/03_linear_system/results/julia.txt`
together with the results of the other languages. To generate those again, see
[`cpp/README.md`](../cpp/README.md#03_linear_system),
[`c/README.md`](../c/README.md#03_linear_system),
[`rust/README.md`](../rust/README.md#03_linear_system),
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
