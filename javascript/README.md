# JavaScript

JavaScript examples, from the basics to an interactive web page that compares the benchmark results
of the other languages in this repository. The basic examples mirror the ones in [`cpp/`](../cpp),
so the languages can be compared side by side.

```
javascript/
├── 01_basics/          Core language features
├── 02_parallel/        Worker threads: computing pi in parallel
└── 03_visualization/   Interactive page with the results of the Hilbert matrix benchmark
```

Unlike the other languages, JavaScript has no solver of its own for the linear system `Hx = b`.
Here it is used for what it does best: showing the results in the browser.

## Requirements

- Node.js 18.14 or newer (the examples were tested with version 26.15.1). Node.js runs JavaScript
  outside the browser.
  - macOS: `brew install node`
  - Ubuntu/Debian: `sudo apt install nodejs`

  Then check the installation with `node --version`.
- A web browser, only for the page in `03_visualization`.
- The examples only use what comes with Node.js and the browser: there is no `package.json` and
  nothing to install with `npm`.

## How to run a JavaScript file

There is no separate compile step, you run the source file (`.js`) directly:

```bash
node file.js
```

The engine of Node.js, V8, translates the code that runs most often to machine code while the
program runs. This is why `07_matrix_vector.js` does a warm-up before measuring times.

---

## 01_basics

Run these commands from inside the folder:

```bash
cd javascript/01_basics
```

| File                  | Topic                                                                                             | Run                        |
| --------------------- | ------------------------------------------------------------------------------------------------- | -------------------------- |
| `01_sum.js`           | Regular and arrow functions, what `+` does with text                                              | `node 01_sum.js`           |
| `02_for_loop.js`      | Classic `for`, custom steps, `for...of`, `forEach`, `reduce`, building arrays with `Array.from`   | `node 02_for_loop.js`      |
| `03_conditionals.js`  | `if` / `else if` / `else`, logical and ternary operators, `switch`, `==` vs `===`, `??` vs `\|\|` | `node 03_conditionals.js`  |
| `04_while_loop.js`    | `while`, `do-while`, returning `-1` when nothing is found, `indexOf`, `find`, `includes`          | `node 04_while_loop.js`    |
| `05_functions.js`     | Copied numbers vs shared arrays, returning an object, default and rest parameters, closures       | `node 05_functions.js`     |
| `06_oop.js`           | Classes, private fields with `#`, getters, inheritance with `extends`, exceptions                 | `node 06_oop.js`           |
| `07_matrix_vector.js` | The product `y = A * x` with a typed array and with nested arrays, timed                          | `node 07_matrix_vector.js` |

Example:

```bash
$ node 01_sum.js
add(2, 3)      = 5
add(1.5, 2.2)  = 3.7
add(2, 3.5)    = 5.5
addArrow(2, 3) = 5
add("2", 3)    = 23
```

Some differences from C++ that show up in these files:

- **Variables have no declared types**, and types are not checked: `add("2", 3)` joins text and
  gives `23` instead of an error.
- **There is one usual type for numbers**, a 64-bit `double`. That is why `3.0` is printed as `3`.
- **`===` compares without converting types**; `==` converts them first, so `0 == "0"` is true.
- **`0`, `""`, `null`, `undefined` and `NaN` count as false.** To use a default only when a value is
  missing, use `??`: `0 ?? 10` gives `0`, but `0 || 10` gives `10`.
- **Arguments are passed by value.** For arrays and objects, the value copied is the reference: a
  function can change the contents of an array, but not make the caller's variable point to another one.
- **No operator overloading.** `a + b` is written `a.add(b)`.
- **Regular arrays can grow and mix types.** A `Float64Array` has a fixed length, holds only doubles
  and stores them in a single block of memory. In `07_matrix_vector.js` both options take almost the
  same time: about 14 to 16 ms with n = 4000 on an Apple M2 (times vary between runs).
- **Memory is managed automatically** by a garbage collector.

---

## 02_parallel

Approximates pi with the midpoint rule for the integral of `4 / (1 + x²)` from 0 to 1, using
n = 50,000,000 terms. It does the sum in the main thread, and then splits it among 1, 2, 4 and 8
workers. Each version is timed 5 times and the best time is kept.

```bash
cd javascript/02_parallel
node 01_threads.js
```

JavaScript code runs in a single thread, so using more processors requires workers from the
`node:worker_threads` module. The same file has two roles: the main program starts the workers, and
each worker runs the file again to compute its part. A worker sends its partial sum back as a
message, and `Promise.all` waits for all of them, so no shared variables or locks are needed.

Example on an Apple M2 (times vary between runs):

```
JavaScript, n = 50000000, cores: 8
no workers:  pi: 3.14159265  time: 0.0446 s
workers: 1  pi: 3.14159265  time: 0.0495 s
workers: 2  pi: 3.14159265  time: 0.0292 s
workers: 4  pi: 3.14159265  time: 0.0193 s
workers: 8  pi: 3.14159265  time: 0.0237 s
```

Four workers are about 2.3 times faster than none, and eight are slower than four. New workers are
created for every measurement, and the time includes starting them: with one worker, that adds about
5 ms.

Compare the times with the versions in other languages, such as [`c/02_parallel`](../c/02_parallel),
[`cpp/02_parallel`](../cpp/02_parallel), [`java/02_parallel`](../java/02_parallel) and
[`rust/02_parallel`](../rust/02_parallel).

---

## 03_visualization

An interactive page with the results of the `03_linear_system` benchmark of the other languages:
solving `Hx = b` for n = 1 to 100, where `H` is the Hilbert matrix. It draws two charts with
logarithmic vertical axes, the relative error and the time per solve, using plain JavaScript and
SVG, without any libraries.

| File            | What it does                                                               |
| --------------- | -------------------------------------------------------------------------- |
| `index.html`    | The page: draws the charts and the legend, and handles the clicks          |
| `build_data.js` | Reads the results files of the other languages and writes `data.js`        |
| `data.js`       | The data used by the page. It is generated: do not edit it by hand         |

### 1. Open the page

`data.js` is already included, so you can open `index.html` directly, without a web server. From the
root of the repository:

```bash
open javascript/03_visualization/index.html       # macOS
xdg-open javascript/03_visualization/index.html   # Linux
```

| Action                                     | Result                                                |
| ------------------------------------------ | ----------------------------------------------------- |
| Click a curve or a name                    | Highlights it and shows a short summary below         |
| Shift + click                              | Adds it to the highlighted ones, or removes it        |
| Click the chart background or **Show all** | Goes back to showing everything                       |

The line style shows how each program runs: solid for compiled languages and libraries, dashed for
languages compiled while running (Julia, Scala and Java), and dotted for interpreted ones. In the
error chart, the horizontal dashed line marks a relative error of 1: above it, the solution has no
correct digits.

### 2. Update the data

After running a benchmark again, regenerate `data.js` and reload the page:

```bash
node javascript/03_visualization/build_data.js
```

It prints `Saved data.js with 15 series`. If the results of a language are missing, the script skips
it and says so. To generate the results of each language, see the `03_linear_system` section of its
README:
[`cpp`](../cpp/README.md#03_linear_system),
[`c`](../c/README.md#03_linear_system),
[`rust`](../rust/README.md#03_linear_system),
[`julia`](../julia/README.md#03_linear_system),
[`scala`](../scala/README.md#03_linear_system),
[`assembly`](../assembly/README.md#03_linear_system),
[`fortran`](../fortran/README.md#03_linear_system),
[`matlab`](../matlab/README.md#03_linear_system),
[`java`](../java/README.md#03_linear_system) and
[`r`](../r/README.md#03_linear_system).

To add another series, add a line to the `SERIES` list in `build_data.js` with its name, file, color,
line style and group.

For a static image of the same comparison, see
[`results/hilbert_all.png`](../results/hilbert_all.png), created by
[`cpp/03_linear_system/02_plot_results.py`](../cpp/03_linear_system/02_plot_results.py).
