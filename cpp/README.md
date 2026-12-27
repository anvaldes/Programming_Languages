# C++

C++ examples, from the basics to a small numerical benchmark against Python.

```
cpp/
├── 01_basics/          Core language features
├── 02_parallel/        Threads: computing pi in parallel (C++ vs Python)
└── 03_linear_system/   Solving Hx = b with the Hilbert matrix (C++ vs Python)
```

## Requirements

- A C++17 compiler: `clang++` (comes with the Xcode Command Line Tools on macOS) or `g++`.
  - macOS: `xcode-select --install`
  - Ubuntu/Debian: `sudo apt install g++`
- Python 3 for the comparison scripts. The `03_linear_system` scripts also need NumPy and Matplotlib:

  ```bash
  pip install numpy matplotlib
  ```

## How to compile and run a C++ file

C++ is compiled: first you turn the source code (`.cpp`) into an executable, then you run that executable.

```bash
clang++ -std=c++17 -O2 -Wall file.cpp -o program   # compile
./program                                          # run
```

| Flag          | Meaning                                                   |
| ------------- | --------------------------------------------------------- |
| `-std=c++17`  | Use the C++17 standard                                    |
| `-O2`         | Turn on optimizations (important for the timing examples) |
| `-Wall`       | Show common warnings                                      |
| `-o program`  | Name of the executable to create (default is `a.out`)     |

You can use `g++` instead of `clang++` with the same flags.

The executables are ignored by git (see `.gitignore`), so you have to compile each program before running it.

---

## 01_basics

Run these commands from inside the folder:

```bash
cd cpp/01_basics
```

| File                  | Topic                                                                     | Compile and run                                                                     |
| --------------------- | ------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| `01_sum.cpp`          | Functions and templates                                                   | `clang++ -std=c++17 -Wall 01_sum.cpp -o sum && ./sum`                               |
| `02_for_loop.cpp`     | Classic and range-based `for` loops                                       | `clang++ -std=c++17 -Wall 02_for_loop.cpp -o for_loop && ./for_loop`                |
| `03_conditionals.cpp` | `if` / `else`, logical operators, the ternary operator                    | `clang++ -std=c++17 -Wall 03_conditionals.cpp -o conditionals && ./conditionals`    |
| `04_while_loop.cpp`   | `while`, `do-while`, `break`                                              | `clang++ -std=c++17 -Wall 04_while_loop.cpp -o while_loop && ./while_loop`          |
| `05_functions.cpp`    | Pass by value, by reference and by const reference; default arguments    | `clang++ -std=c++17 -Wall 05_functions.cpp -o functions && ./functions`             |
| `06_oop.cpp`          | Classes, `const` methods, operator overloading, exceptions               | `clang++ -std=c++17 -Wall 06_oop.cpp -o oop && ./oop`                               |
| `07_matrix_vector.cpp`| A `Matrix` class stored in a flat array, and the product `y = A * x`     | `clang++ -std=c++17 -Wall 07_matrix_vector.cpp -o matrix_vector && ./matrix_vector` |

Example:

```bash
$ clang++ -std=c++17 -Wall 01_sum.cpp -o sum && ./sum
add_integers(2, 3) = 5
add(2, 3)          = 5
add(1.5, 2.2)      = 3.7
```

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms. The sum is split among 1, 2, 4 and 8 workers, and each run is timed.

- `01_threads.cpp`: C++ with `std::thread`.
- `01_threads.py`: Python with `ProcessPoolExecutor` (processes rather than threads, because of Python's GIL).

```bash
cd cpp/02_parallel

# C++ (use -O2, otherwise the timings are not meaningful)
clang++ -std=c++17 -O2 -Wall 01_threads.cpp -o threads
./threads

# Python
python3 01_threads.py
```

On Linux with `g++`, you may need to add `-pthread`:

```bash
g++ -std=c++17 -O2 -Wall -pthread 01_threads.cpp -o threads
```

Each line of output shows the number of workers, the value of pi and the time taken, so you can
compare how each language scales with more workers. The Python version is much slower: expect it
to take a while.

---

## 03_linear_system

Solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix, `H(i, j) = 1 / (i + j + 1)`,
and `b = H * [1, 1, ..., 1]`, so the exact solution is all ones. The Hilbert matrix is very
ill-conditioned, so the relative error grows quickly with n. Each solve is repeated 100 times
and the time is averaged.

| File                     | What it does                                                         |
| ------------------------ | -------------------------------------------------------------------- |
| `01_hilbert.cpp`         | Gaussian elimination with partial pivoting in C++                    |
| `01_hilbert_native.py`   | The same algorithm in plain Python (lists and loops)                 |
| `01_hilbert.py`          | Python with `numpy.linalg.solve` (also prints the condition number)  |
| `02_plot_results.py`     | Plots relative error and time for all the languages                  |

Run the solvers from inside the folder, because their output is saved to `results/` using relative
paths:

```bash
cd cpp/03_linear_system
```

### 1. Run the three solvers and save their output

```bash
mkdir -p results

# C++
clang++ -std=c++17 -O2 -Wall 01_hilbert.cpp -o hilbert
./hilbert > results/cpp.txt

# Python, native
python3 01_hilbert_native.py > results/native.txt

# Python, NumPy
python3 01_hilbert.py > results/numpy.txt
```

Each output file has two header lines followed by one row per n:
`n`, `relative error`, `time (us)` (plus `condition number` for the NumPy version).
Leave out `> results/...` to print the table on screen instead.

### 2. Plot the comparison with the other languages

The plot script reads the three files in `cpp/03_linear_system/results/` together with the results of
the other languages. To generate those again, see
[`c/README.md`](../c/README.md#03_linear_system),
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
