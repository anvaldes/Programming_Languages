# Fortran

Modern Fortran examples, from the basics to a small numerical benchmark against the other languages
in this repository.

```
fortran/
├── 01_basics/          Core language features
├── 02_parallel/        OpenMP: computing pi in parallel
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (own solver vs LAPACK)
```

## Requirements

- The `gfortran` compiler, which is part of GCC and includes OpenMP.
  - macOS: `brew install gcc`
  - Ubuntu/Debian: `sudo apt install gfortran`
- LAPACK, only for `03_linear_system`.
  - macOS: nothing to install, it comes with the system in the Accelerate framework
  - Ubuntu/Debian: `sudo apt install liblapack-dev`
- Python 3 with NumPy and Matplotlib, only to plot the comparison:

  ```bash
  pip install numpy matplotlib
  ```

## How to compile and run a Fortran file

Fortran is compiled: first you turn the source code (`.f90`) into an executable, then you run that executable.

```bash
gfortran -std=f2018 -O2 -Wall file.f90 -o program   # compile
./program                                           # run
```

| Flag          | Meaning                                                             |
| ------------- | ------------------------------------------------------------------- |
| `-std=f2018`  | Use the Fortran 2018 standard                                       |
| `-O2`         | Turn on optimizations (important for the timing examples)           |
| `-Wall`       | Show common warnings                                                |
| `-o program`  | Name of the executable to create (default is `a.out`)               |
| `-fopenmp`    | Turn on OpenMP (only for `02_parallel`)                             |
| `-J folder`   | Folder for the `.mod` files (default is the current folder)         |

When a file contains a `module`, the compiler also creates a `.mod` file that describes it. The
executables and the `.mod` files are ignored by git (see `.gitignore`), so you have to compile each
program before running it.

---

## 01_basics

Run these commands from inside the folder:

```bash
cd fortran/01_basics
```

| File                   | Topic                                                                            | Compile and run                                                                         |
| ---------------------- | -------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| `01_sum.f90`           | Modules, functions and generic names                                             | `gfortran -std=f2018 -Wall 01_sum.f90 -o sum && ./sum`                                  |
| `02_for_loop.f90`      | `do` loops, steps, implied `do`                                                  | `gfortran -std=f2018 -Wall 02_for_loop.f90 -o for_loop && ./for_loop`                   |
| `03_conditionals.f90`  | `if` / `else`, logical operators, `merge`, `select case`                         | `gfortran -std=f2018 -Wall 03_conditionals.f90 -o conditionals && ./conditionals`       |
| `04_while_loop.f90`    | `do while`, endless `do` with `exit`, `findloc`                                  | `gfortran -std=f2018 -Wall 04_while_loop.f90 -o while_loop && ./while_loop`             |
| `05_functions.f90`     | Functions and subroutines, `intent`, `value`, `elemental`, optional arguments    | `gfortran -std=f2018 -Wall 05_functions.f90 -o functions && ./functions`                |
| `06_oop.f90`           | Derived types, bound procedures, operator overloading, inheritance, polymorphism | `gfortran -std=f2018 -Wall 06_oop.f90 -o oop && ./oop`                                  |
| `07_matrix_vector.f90` | The product `y = A * x` by rows, by columns and with `matmul`, timed             | `gfortran -std=f2018 -O2 -Wall 07_matrix_vector.f90 -o matrix_vector && ./matrix_vector` |

Example:

```bash
$ gfortran -std=f2018 -Wall 01_sum.f90 -o sum && ./sum
add_integers(2, 3) = 5
add(2, 3)          = 5
add(1.5, 2.2)      = 3.7
```

Some differences from C++ that show up in these files:

- **Indices start at 1**, and `do i = 1, n` includes both ends.
- **Matrices are stored by columns**, not by rows. Loops are faster when the first index changes
  fastest. With n = 4000 on an Apple M2, `07_matrix_vector.f90` takes about 33 ms by rows and
  5 ms by columns (times vary between runs).
- **Arrays are part of the language.** They know their size, and `a + b`, `sum(a)`, `a(2:5)` or
  `matmul(A, x)` work without loops or libraries.
- **Arguments are normally passed by reference.** `intent(in)`, `intent(out)` and `intent(inout)`
  say how each one is used; `value` asks for a copy.
- **Functions return a value; subroutines do not**, and are run with `call`.
- **No exceptions.** Conditions are checked before operating, or an error code is returned.
- **Upper and lower case are the same**: `A` and `a` are the same variable.

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms. The sum is split among 1, 2, 4 and 8 threads with OpenMP, and each run is
timed (best of 5).

```bash
cd fortran/02_parallel

# use -O2, otherwise the timings are not meaningful
gfortran -std=f2018 -O2 -Wall -fopenmp 01_threads.f90 -o threads
./threads
```

There is no code to create or join threads. A directive before the loop does it all:

```fortran
!$omp parallel do num_threads(num_workers) private(x) reduction(+:total)
```

`private(x)` gives each thread its own `x`, and `reduction(+:total)` gives each thread its own
partial sum and adds them all at the end.

Each line of output shows the number of workers, the value of pi and the time taken. Example on an
Apple M2 (times vary between runs):

```
Fortran, n = 50000000, threads available: 8
workers: 1  pi: 3.14159265  time: 0.0439 s
workers: 2  pi: 3.14159265  time: 0.0230 s
workers: 4  pi: 3.14159265  time: 0.0121 s
workers: 8  pi: 3.14159265  time: 0.0093 s
```

Compare the times with the versions that create their threads explicitly, such as
[`c/02_parallel`](../c/02_parallel) and [`cpp/02_parallel`](../cpp/02_parallel).

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix and `b = H * [1, 1, ..., 1]`, so
the exact solution is all ones. Indices start at 1, so here `H(i, j) = 1 / (i + j - 1)`; it is the
same matrix as in the other languages. The Hilbert matrix is very ill-conditioned, so the relative
error grows quickly with n.

`01_hilbert.f90` solves each system in two ways:

| Solver         | What it does                                                               |
| -------------- | -------------------------------------------------------------------------- |
| `solve`        | Gaussian elimination with partial pivoting, written to work by columns     |
| LAPACK `dgesv` | LU factorization with partial pivoting, from the standard linear algebra library |

Each solve is repeated 100 times, the block is timed 20 times, and the best average is kept.

### 1. Run the solvers and save their output

Run these commands from the **root of the repository**, not from inside the folder: the program
writes to `fortran/03_linear_system/results/` using a path relative to the root, and stops with
`Cannot open file` if it does not find that folder.

```bash
mkdir -p fortran/03_linear_system/results

# macOS
gfortran -std=f2018 -O2 -Wall -J fortran/03_linear_system \
    fortran/03_linear_system/01_hilbert.f90 \
    -o fortran/03_linear_system/hilbert -framework Accelerate

./fortran/03_linear_system/hilbert
```

On Linux, replace `-framework Accelerate` with `-llapack -lblas`.

The program prints a table with both solvers on screen and overwrites these two files:

- `results/fortran.txt`: our own solver
- `results/lapack.txt`: LAPACK

Each file has two header lines followed by one row per n: `n`, `relative error`, `time (us)`.

In the saved results, our solver is faster up to n = 11, where calling LAPACK has a fixed
cost, but at n = 100 LAPACK is more than three times faster (about 42 µs against 140 µs). For large
n both have relative errors above 1: the problem is the matrix, not the solver.

### 2. Plot the comparison with the other languages

The plot script lives in the C++ folder and reads both Fortran files together with the results of
the other languages. To generate those again, see
[`cpp/README.md`](../cpp/README.md#03_linear_system),
[`c/README.md`](../c/README.md#03_linear_system),
[`rust/README.md`](../rust/README.md#03_linear_system),
[`julia/README.md`](../julia/README.md#03_linear_system),
[`scala/README.md`](../scala/README.md#03_linear_system),
[`assembly/README.md`](../assembly/README.md#03_linear_system),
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
