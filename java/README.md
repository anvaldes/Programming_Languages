# Java

Java examples, from the basics to a small numerical benchmark against the other languages in this
repository. The examples mirror the ones in [`cpp/`](../cpp), so the languages can be compared side
by side.

```
java/
├── 01_basics/          Core language features
├── 02_parallel/        Threads: computing pi with a thread pool and with a parallel stream
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (compared with the other languages)
```

## Requirements

- A Java Development Kit (JDK), version 21 or newer (the examples were tested with OpenJDK 27).
  Version 21 introduced the pattern matching in `switch` used in `06_oop.java`.
  - macOS: `brew install openjdk`
  - Ubuntu/Debian: `sudo apt install openjdk-21-jdk`

  Then check the installation with `java -version`. On macOS, if it answers
  `Unable to locate a Java Runtime`, add the Homebrew version to your `PATH`:

  ```bash
  export PATH="$(brew --prefix openjdk)/bin:$PATH"
  ```

  Add that line to `~/.zshrc` to make it permanent.
- The examples only use the Java standard library: no Maven or Gradle project is needed.
- Python 3 with NumPy and Matplotlib, only to draw the comparison plot in `03_linear_system`:

  ```bash
  pip install numpy matplotlib
  ```

## How to run a Java file

One command compiles the file in memory and runs it, without creating any `.class` files:

```bash
java file.java
```

Java is compiled to bytecode, which the Java virtual machine (JVM) translates to machine code while
the program runs. This is why the first calls to a method are slower, and why the timing examples do
a warm-up first.

Each file is an independent program with its own `main` method. Normally a Java file has the same
name as its class, but this is only required for `public` classes. The classes here are not public,
so a file can be called `01_sum.java` and contain the class `Sum`.

---

## 01_basics

Run these commands from inside the folder:

```bash
cd java/01_basics
```

| File                    | Topic                                                                                              | Run                          |
| ----------------------- | -------------------------------------------------------------------------------------------------- | ---------------------------- |
| `01_sum.java`           | Static methods, overloading, generic methods (`<T extends Number>`)                                | `java 01_sum.java`           |
| `02_for_loop.java`      | Classic and enhanced `for` loops, custom steps, array `length`, streams                            | `java 02_for_loop.java`      |
| `03_conditionals.java`  | `if` / `else if` / `else`, logical and ternary operators, `switch` with arrows, `==` vs `equals`   | `java 03_conditionals.java`  |
| `04_while_loop.java`    | `while`, `do-while`, returning `-1` or an `OptionalInt` when nothing is found                      | `java 04_while_loop.java`    |
| `05_functions.java`     | Pass by value, records to return several values, overloading, varargs, lambdas                     | `java 05_functions.java`     |
| `06_oop.java`           | Classes, `private` and `final`, sealed interfaces, records, pattern matching, exceptions           | `java 06_oop.java`           |
| `07_matrix_vector.java` | The product `y = A * x` with a flat array and with `double[][]`, timed                             | `java 07_matrix_vector.java` |

Example:

```bash
$ java 01_sum.java
add(2, 3)          = 5
add(1.5, 2.2)      = 3.7
add(2, 3.5)        = 5.5
addNumbers(2, 3.5) = 5.5
```

Some differences from C++ that show up in these files:

- **Everything lives inside a class.** There are no free functions: they are `static` methods.
- **Arguments are always passed by value.** For arrays and objects, the value copied is the
  reference: a method can change the contents of an array, but not make the caller's variable point
  to another one.
- **No default arguments.** Overloading is used instead: `scaled(x)` calls `scaled(x, 10.0)`.
- **No operator overloading.** `a + b` is written `a.add(b)`.
- **`==` on objects compares references**, not contents. Text is compared with `equals`.
- **Arrays know their length** and start filled with zeros. An index out of range throws an exception.
- **A `double[][]` is an array of separate rows**, not a single block of memory. In
  `07_matrix_vector.java` both options take almost the same time when going by rows: about 14 ms
  with n = 4000 on an Apple M2 (times vary between runs).
- **Memory is managed automatically** by the garbage collector of the JVM.

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms. It does the sum in two ways, each timed after a warm-up (best of 5):

| Version         | What it does                                                                              |
| --------------- | ----------------------------------------------------------------------------------------- |
| Thread pool     | Splits the sum among 1, 2, 4 and 8 threads with an `ExecutorService`                      |
| Parallel stream | `LongStream.range(0, n).parallel()`: Java splits the work among the processors by itself  |

```bash
cd java/02_parallel
java 01_threads.java
```

In the thread pool, each task returns its partial sum in a `Future`, and `get()` waits for the
result, so no shared variables or locks are needed.

Example on an Apple M2 (times vary between runs):

```
Java, n = 50000000, processors: 8
workers: 1    pi: 3.14159265  time: 0.0436 s
workers: 2    pi: 3.14159265  time: 0.0230 s
workers: 4    pi: 3.14159265  time: 0.0120 s
workers: 8    pi: 3.14159265  time: 0.0091 s
parallel stream: pi: 3.14159265  time: 0.0357 s
```

The parallel stream needs less code, but in this run it was about 4 times slower than the pool with
8 threads.

Compare the times with the versions in other languages, such as [`c/02_parallel`](../c/02_parallel),
[`cpp/02_parallel`](../cpp/02_parallel), [`fortran/02_parallel`](../fortran/02_parallel) and
[`scala/02_parallel`](../scala/02_parallel), which also runs on the JVM.

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix, `H(i, j) = 1 / (i + j + 1)`,
and `b = H * [1, 1, ..., 1]`, so the exact solution is all ones. The Hilbert matrix is very
ill-conditioned, so the relative error grows quickly with n.

| File              | What it does                                                         |
| ----------------- | -------------------------------------------------------------------- |
| `01_hilbert.java` | Gaussian elimination with partial pivoting, matrix stored row by row |

It is the same algorithm as [`cpp/03_linear_system/01_hilbert.cpp`](../cpp/03_linear_system/01_hilbert.cpp).
After a warm-up, each solve is repeated 100 times, the block is timed 20 times, and the best average
is kept.

### 1. Run the solver and save its output

```bash
cd java/03_linear_system
mkdir -p results
java 01_hilbert.java > results/java.txt
```

The output file has two header lines followed by one row per n:
`n`, `relative error`, `time (us)`. Leave out `> results/java.txt` to print the table on screen instead.

In the saved results, n = 100 takes about 108 µs, against 88 µs in C++ and 85 µs in Scala. Times vary
between runs: another run on the same Apple M2 took 84 µs. From n = 13 the relative error is above 1:
the problem is the matrix, not the solver.

### 2. Plot the comparison with the other languages

The plot script lives in the C++ folder and reads `java/03_linear_system/results/java.txt`
together with the results of the other languages. To generate those again, see
[`cpp/README.md`](../cpp/README.md#03_linear_system),
[`c/README.md`](../c/README.md#03_linear_system),
[`rust/README.md`](../rust/README.md#03_linear_system),
[`julia/README.md`](../julia/README.md#03_linear_system),
[`scala/README.md`](../scala/README.md#03_linear_system),
[`assembly/README.md`](../assembly/README.md#03_linear_system),
[`fortran/README.md`](../fortran/README.md#03_linear_system),
[`matlab/README.md`](../matlab/README.md#03_linear_system) and
[`r/README.md`](../r/README.md#03_linear_system). Then run this from the root of the
repository:

```bash
python3 cpp/03_linear_system/02_plot_results.py
```

This saves the figure to `results/hilbert_all.png`, in the root of the repository, and opens it in a
window. If the results of a language are missing, the script skips it.

![Hilbert comparison](../results/hilbert_all.png)
