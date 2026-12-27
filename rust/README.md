# Rust

Rust examples, from the basics to a small numerical benchmark against C, C++, Julia and Python.
The examples mirror the ones in [`cpp/`](../cpp), so the languages can be compared side by side.

```
rust/
├── 01_basics/          Core language features
├── 02_parallel/        Threads: computing pi in parallel with std::thread
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (compared with C, C++, Julia and Python)
```

## Requirements

- The Rust compiler `rustc`. The recommended way to install it is `rustup`:
  - macOS / Linux: `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh`
  - macOS with Homebrew: `brew install rustup` and then `rustup-init`

  Then open a new terminal and check the installation with `rustc --version`.
- The examples only use the Rust standard library (`std`): there is nothing extra to install,
  and no Cargo project is needed.
- Python 3 with NumPy and Matplotlib, only to draw the comparison plot in `03_linear_system`:

  ```bash
  pip install numpy matplotlib
  ```

## How to compile and run a Rust file

Rust is compiled: first you turn the source code (`.rs`) into an executable, then you run that executable.

```bash
rustc --edition 2021 -O file.rs -o program   # compile
./program                                    # run
```

| Flag               | Meaning                                                              |
| ------------------ | -------------------------------------------------------------------- |
| `--edition 2021`   | Use the Rust 2021 edition                                            |
| `-O`               | Turn on optimizations (important for the timing examples)            |
| `-o program`       | Name of the executable to create (default is the file name, `file`)  |

Warnings are shown by default, so there is no equivalent of `-Wall`. Without `-O`, Rust builds
in debug mode, which also checks every arithmetic operation for overflow: the code is much slower.

The executables are ignored by git (see `.gitignore`), so you have to compile each program before running it.

---

## 01_basics

Run these commands from inside the folder:

```bash
cd rust/01_basics
```

| File                   | Topic                                                                                           | Compile and run                                                                  |
| ---------------------- | ----------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| `01_sum.rs`            | Typed and generic functions (`T: Add`)                                                          | `rustc --edition 2021 01_sum.rs -o sum && ./sum`                                 |
| `02_for_loop.rs`       | Ranges (`0..5`, `2..=10`), `rev`, `step_by`, looping over elements, `enumerate`                 | `rustc --edition 2021 02_for_loop.rs -o for_loop && ./for_loop`                  |
| `03_conditionals.rs`   | `if` / `else if` / `else`, logical operators, `if` as an expression, `match` with ranges        | `rustc --edition 2021 03_conditionals.rs -o conditionals && ./conditionals`      |
| `04_while_loop.rs`     | `while`, `loop` with `break` instead of `do-while`, `Option` (`Some` / `None`)                  | `rustc --edition 2021 04_while_loop.rs -o while_loop && ./while_loop`            |
| `05_functions.rs`      | Pass by value, borrowing with `&` and `&mut`, returning several values, ownership and moves    | `rustc --edition 2021 05_functions.rs -o functions && ./functions`               |
| `06_oop.rs`            | `struct` + `impl`, operator overloading, `Display`, `Result` and `?`, traits and `dyn`          | `rustc --edition 2021 06_oop.rs -o oop && ./oop`                                 |
| `07_matrix_vector.rs`  | A `Matrix` struct stored in a flat `Vec`, indexing with `A[(i, j)]`, and the product `y = A * x` | `rustc --edition 2021 07_matrix_vector.rs -o matrix_vector && ./matrix_vector`   |

Example:

```bash
$ rustc --edition 2021 01_sum.rs -o sum && ./sum
add_integers(2, 3) = 5
add(2, 3)          = 5
add(1.5, 2.2)      = 3.7
```

Some differences from C++ that show up in these files:

- **Ownership and borrowing.** Every value has a single owner. Functions borrow data with `&`
  (read only) or `&mut` (read and write); passing it without `&` moves it, and the original can no
  longer be used. Memory is freed automatically when the owner goes out of scope.
- **No classes or inheritance.** Data goes in a `struct`, methods in an `impl` block, and shared
  behaviour in a `trait`.
- **No exceptions.** Functions return `Result` (`Ok` / `Err`) or `Option` (`Some` / `None`), and
  the caller handles them with `match`, `if let` or `?`.
- **No automatic type conversions.** `add(2, 3.5)` does not compile; conversions are written
  explicitly with `as`, for example `n as f64`.

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms. The sum is split among 1, 2, 4 and 8 threads created with `thread::spawn`,
and each run is timed (best of 5).

```bash
cd rust/02_parallel

# use -O, otherwise the timings are not meaningful
rustc --edition 2021 -O 01_threads.rs -o threads
./threads
```

Each thread returns its partial sum, and `join` collects the results, so no shared variables or
locks are needed. Each line of output shows the number of workers, the value of pi and the time
taken. Compare the times with the C++ and Python versions in [`cpp/02_parallel`](../cpp/02_parallel),
the C version in [`c/02_parallel`](../c/02_parallel) and the Julia version in
[`julia/02_parallel`](../julia/02_parallel).

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix, `H(i, j) = 1 / (i + j + 1)`,
and `b = H * [1, 1, ..., 1]`, so the exact solution is all ones. The Hilbert matrix is very
ill-conditioned, so the relative error grows quickly with n.

| File            | What it does                                                         |
| --------------- | -------------------------------------------------------------------- |
| `01_hilbert.rs` | Gaussian elimination with partial pivoting, matrix stored row by row |

It is the same algorithm as [`cpp/03_linear_system/01_hilbert.cpp`](../cpp/03_linear_system/01_hilbert.cpp).
Each solve is repeated 100 times, the block is timed 20 times, and the best average is kept.

### 1. Run the solver and save its output

```bash
cd rust/03_linear_system
mkdir -p results
rustc --edition 2021 -O 01_hilbert.rs -o hilbert
./hilbert > results/rust.txt
```

The output file has two header lines followed by one row per n:
`n`, `relative error`, `time (us)`. Leave out `> results/rust.txt` to print the table on screen instead.

### 2. Plot the comparison with the other languages

The plot script lives in the C++ folder and reads `rust/03_linear_system/results/rust.txt`
together with the results of the other languages. To generate those again, see
[`cpp/README.md`](../cpp/README.md#03_linear_system),
[`c/README.md`](../c/README.md#03_linear_system),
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
