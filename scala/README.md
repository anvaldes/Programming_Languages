# Scala

Scala 3 examples, from the basics to a small numerical benchmark against C, C++, Rust, Julia,
Assembly and Python. The examples mirror the ones in [`cpp/`](../cpp), so the languages can be
compared side by side.

```
scala/
├── 01_basics/          Core language features
├── 02_parallel/        Threads: computing pi in parallel with Futures
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (compared with the other languages)
```

## Requirements

- Scala 3 with the `scala` command that includes Scala CLI (Scala 3.5 or later).
  - macOS with Homebrew: `brew install scala`
  - Other systems: follow the instructions at <https://www.scala-lang.org/download/>

  Check the installation with `scala version`.
- A Java virtual machine (JVM), because Scala runs on it. If none is installed, the `scala` command
  downloads one the first time.
- The examples only use the Scala and Java standard libraries: no sbt project is needed.
- Python 3 with NumPy and Matplotlib, only to draw the comparison plot in `03_linear_system`:

  ```bash
  pip install numpy matplotlib
  ```

## How to run a Scala file

One command compiles the file and runs it:

```bash
scala run file.scala
```

Scala is compiled to bytecode, which the JVM translates to machine code while the program runs. This
is why the first calls to a function are slower, and why the timing examples do a warm-up first.

Run one file at a time, always giving its name. Each file is an independent program with its own
`@main` function, and some of them define functions with the same name.

The compiled files are saved in `.scala-build/`, which is ignored by git (see `.gitignore`).

---

## 01_basics

Run these commands from inside the folder:

```bash
cd scala/01_basics
```

| File                      | Topic                                                                                              | Run                                |
| ------------------------- | -------------------------------------------------------------------------------------------------- | ---------------------------------- |
| `01_sum.scala`            | Typed and generic functions (`Numeric[T]`), string interpolation with `s"..."`                     | `scala run 01_sum.scala`           |
| `02_for_loop.scala`       | Ranges (`until`, `to`, `by`), looping over elements, `zipWithIndex`, `for` / `yield`               | `scala run 02_for_loop.scala`      |
| `03_conditionals.scala`   | `if` / `else if` / `else` as an expression, logical operators, `match` with conditions             | `scala run 03_conditionals.scala`  |
| `04_while_loop.scala`     | `while`, how to write a `do-while` in Scala 3, `Option` (`Some` / `None`)                          | `scala run 04_while_loop.scala`    |
| `05_functions.scala`      | Default and named arguments, returning several values, functions as arguments                      | `scala run 05_functions.scala`     |
| `06_oop.scala`            | Classes, operator overloading, `sealed trait`, `case class`, pattern matching, exceptions          | `scala run 06_oop.scala`           |
| `07_matrix_vector.scala`  | A `Matrix` class with `A(i, j)` indexing, and `y = A * x` in imperative and functional style       | `scala run 07_matrix_vector.scala` |

Example:

```bash
$ scala run 01_sum.scala
addIntegers(2, 3) = 5
add(2, 3)         = 5
add(1.5, 2.2)     = 3.7
```

Some differences from C++ that show up in these files:

- **Indentation defines the blocks.** Scala 3 does not need braces or semicolons.
- **Almost everything is an expression.** `if` and `match` produce a value, and a function returns
  its last expression, without writing `return`.
- **Immutable by default.** `val` cannot be reassigned, `var` can, and `Vector` and `List` never
  change: operations on them return a new collection. `Array` is mutable.
- **Functions are values.** They can be passed to other functions, as in `values.map(square)`.
- **Memory is managed automatically** by the garbage collector of the JVM.

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms. The sum is split among 1, 2, 4 and 8 `Future`s, which run on a pool with that
same number of threads, and each run is timed (best of 5, after a warm-up).

```bash
cd scala/02_parallel
scala run 01_threads.scala
```

Each `Future` returns its partial sum, and `Future.sequence` collects the results, so no shared
variables or locks are needed. Each line of output shows the number of workers, the value of pi and
the time taken. Decimals are printed with a comma if your system's regional settings use one.

Compare the times with the versions in C++ and Python ([`cpp/02_parallel`](../cpp/02_parallel)),
C ([`c/02_parallel`](../c/02_parallel)), Rust ([`rust/02_parallel`](../rust/02_parallel)) and
Julia ([`julia/02_parallel`](../julia/02_parallel)).

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix, `H(i, j) = 1 / (i + j + 1)`,
and `b = H * [1, 1, ..., 1]`, so the exact solution is all ones. The Hilbert matrix is very
ill-conditioned, so the relative error grows quickly with n.

| File               | What it does                                                         |
| ------------------ | -------------------------------------------------------------------- |
| `01_hilbert.scala` | Gaussian elimination with partial pivoting, matrix stored row by row |

It is the same algorithm as [`cpp/03_linear_system/01_hilbert.cpp`](../cpp/03_linear_system/01_hilbert.cpp).
After a warm-up, each solve is repeated 100 times, the block is timed 20 times, and the best average
is kept. `solve` uses `while` loops because they are the fastest loops on the JVM.

### 1. Run the solver and save its output

```bash
cd scala/03_linear_system
mkdir -p results
scala run 01_hilbert.scala > results/scala.txt
```

The output file has two header lines followed by one row per n:
`n`, `relative error`, `time (us)`. Leave out `> results/scala.txt` to print the table on screen instead.

### 2. Plot the comparison with the other languages

The plot script lives in the C++ folder and reads `scala/03_linear_system/results/scala.txt`
together with the results of the other languages. To generate those again, see
[`cpp/README.md`](../cpp/README.md#03_linear_system),
[`c/README.md`](../c/README.md#03_linear_system),
[`rust/README.md`](../rust/README.md#03_linear_system),
[`julia/README.md`](../julia/README.md#03_linear_system),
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
