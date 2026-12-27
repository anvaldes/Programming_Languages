# Programming Languages

The same small programs written in 11 languages, to compare how each one looks and how fast it runs:
C++, C, Rust, Fortran, ARM64 assembly, Julia, Scala, Java, MATLAB/Octave, R and JavaScript.

Most languages also solve the same linear system, which gives this comparison:

![Relative error and execution time when solving Hx = b with the Hilbert matrix, for each language](results/hilbert_all.png)

There is also an [interactive version of this chart](#interactive-page) that runs in the browser.

## Contents

Each folder has its own README with the requirements, the commands and an explanation of every file.

| Folder                    | Language       | How to run a file                                    |
| ------------------------- | -------------- | ---------------------------------------------------- |
| [`cpp/`](cpp)             | C++            | `clang++ -std=c++17 -O2 file.cpp -o program`         |
| [`c/`](c)                 | C              | `clang -std=c11 -O2 file.c -o program`               |
| [`rust/`](rust)           | Rust           | `rustc --edition 2021 -O file.rs -o program`         |
| [`fortran/`](fortran)     | Fortran        | `gfortran -std=f2018 -O2 file.f90 -o program`        |
| [`assembly/`](assembly)   | ARM64 assembly | `clang -O2 file_main.c file.s -o program`            |
| [`julia/`](julia)         | Julia          | `julia file.jl`                                      |
| [`scala/`](scala)         | Scala          | `scala run file.scala`                               |
| [`java/`](java)           | Java           | `java file.java`                                     |
| [`matlab/`](matlab)       | MATLAB/Octave  | `octave file.m`                                      |
| [`r/`](r)                 | R              | `Rscript file.R`                                     |
| [`javascript/`](javascript) | JavaScript   | `node file.js`                                       |

The first five commands create an executable, which you then run with `./program`. The assembly
examples need a Mac with Apple Silicon.

Every language is organized in the same way:

- **`01_basics`**: sums, loops, conditionals, functions, classes or their equivalent, and a
  matrix-vector product.
- **`02_parallel`**: an approximation of pi, or a dot product with SIMD instructions in assembly.
- **`03_linear_system`**: the benchmark described below. JavaScript has `03_visualization` instead,
  with the interactive page.

## The benchmark

Each program solves `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix,
`H(i, j) = 1 / (i + j + 1)` with indices starting at 0, and `b` is chosen so that the exact solution
is all ones. The hand-written versions use Gaussian elimination with partial pivoting. The others
call an optimized library.

Time per solve at n = 100, from the saved results:

| Hand-written    | Time (µs) |
| --------------- | --------: |
| C               |        83 |
| Scala           |        85 |
| C++             |        88 |
| Rust            |        93 |
| Java            |       108 |
| Assembly        |       133 |
| Fortran         |       140 |
| Julia           |       203 |
| R               |      1794 |
| MATLAB/Octave   |      3252 |
| Python (native) |     12616 |

| Library                | Time (µs) |
| ---------------------- | --------: |
| Fortran (LAPACK)       |        42 |
| R (`solve`)            |       120 |
| Python (NumPy)         |       121 |
| MATLAB/Octave (`A \ b`) |      122 |

- **Compiled languages are close to each other**, including those compiled while running (Julia,
  Scala and Java). Small differences mean little, because times vary between runs.
- **Interpreted loops are much slower**: native Python takes about 150 times as long as C. Calling a
  library avoids most of that cost.
- **The error does not depend on the language.** The Hilbert matrix is very ill-conditioned, so from
  n = 13 or 14 the relative error is above 1 in every version, and the solution has no correct digits.

## Interactive page

The page shows the same two charts and lets you highlight one or several languages. You need
[Node.js](https://nodejs.org) 18.14 or newer (`brew install node` on macOS). Run these commands from
the root of the repository:

1. Collect the results of all the languages into `data.js`. The repository already includes this
   file, so this step is only needed after running a benchmark again:

   ```bash
   node javascript/03_visualization/build_data.js
   ```

2. Start a local web server with Node.js:

   ```bash
   npx http-server javascript/03_visualization -a 127.0.0.1 -p 8080 -c-1
   ```

   The first time, `npx` asks for permission to download the `http-server` package. `-c-1` turns off
   the cache, so the page always shows the latest data.

3. Open <http://127.0.0.1:8080> in the browser. To stop the server, press `Ctrl + C` in the terminal.

Click a curve or a name to highlight it, and use Shift + click to compare several. Click the
background to show everything again.

The page also works without a server: just open `javascript/03_visualization/index.html` in the
browser.

## Update the static chart

After running a benchmark again, redraw the image at the top of this page. This needs Python 3:

```bash
pip install numpy matplotlib
python3 cpp/03_linear_system/02_plot_results.py
```

The script saves the figure to `results/hilbert_all.png` and opens it in a window. To run the
benchmark of each language, see the `03_linear_system` section of its README.
