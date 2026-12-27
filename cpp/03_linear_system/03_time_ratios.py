import csv
import math
from pathlib import Path

# Repository root: two folders above this file
ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "results" / "time_ratio_vs_python.csv"

BASELINE = "cpp/03_linear_system/results/native.txt"

HAND_WRITTEN = {
    "C++": "cpp/03_linear_system/results/cpp.txt",
    "C": "c/03_linear_system/results/c.txt",
    "Rust": "rust/03_linear_system/results/rust.txt",
    "Fortran": "fortran/03_linear_system/results/fortran.txt",
    "Assembly": "assembly/03_linear_system/results/assembly.txt",
    "Julia": "julia/03_linear_system/results/julia.txt",
    "Scala": "scala/03_linear_system/results/scala.txt",
    "Java": "java/03_linear_system/results/java.txt",
    "MATLAB/Octave": "matlab/03_linear_system/results/matlab.txt",
    "R": "r/03_linear_system/results/r.txt",
    "Python (native)": BASELINE,
}

LIBRARIES = {
    "Fortran (LAPACK)": "fortran/03_linear_system/results/lapack.txt",
    "Python (NumPy)": "cpp/03_linear_system/results/numpy.txt",
    "MATLAB/Octave (`A \\ b`)": "matlab/03_linear_system/results/backslash.txt",
    "R (`solve`)": "r/03_linear_system/results/r_solve.txt",
}


def read_times(relative_path):
    # Skip the two header lines; the columns are: n, relative error, time
    lines = (ROOT / relative_path).read_text().splitlines()[2:]
    rows = [line.split() for line in lines if line.strip()]
    return {int(row[0]): float(row[2]) for row in rows}


def mean_from(ratios, first_n):
    values = [ratio for n, ratio in ratios.items() if n >= first_n]
    return sum(values) / len(values)


python = read_times(BASELINE)
ratios = {}
for label, path in (HAND_WRITTEN | LIBRARIES).items():
    times = read_times(path)
    if times.keys() != python.keys():
        raise SystemExit(f"{label}: the values of n do not match those of Python")
    ratios[label] = {n: times[n] / python[n] for n in python}

# One row per n, one column per implementation
with OUTPUT.open("w", newline="") as file:
    writer = csv.writer(file, lineterminator="\n")
    writer.writerow(["n", *(label.replace("`", "") for label in ratios)])
    for n in python:
        writer.writerow([n, *(f"{ratios[label][n]:.6f}" for label in ratios)])

# Markdown tables for the README, fastest first
for title, group in (("Hand-written", HAND_WRITTEN), ("Library", LIBRARIES)):
    print(f"| {title} | Mean, n = 1–100 | Mean, n = 10–100 |")
    print("| --- | ---: | ---: |")
    for label in sorted(group, key=lambda label: mean_from(ratios[label], 10)):
        all_n, from_10 = mean_from(ratios[label], 1), mean_from(ratios[label], 10)
        print(f"| {label} | {all_n:.4f} | {from_10:.4f} |")
    print()

# Rankings of the hand-written versions, which all use the same algorithm
for first_n in (1, 10):
    means = {label: mean_from(ratios[label], first_n) for label in HAND_WRITTEN}
    print(f"**Ranking for n = {first_n}–100**\n")
    print("| Position | Language | Mean ratio | log10(mean ratio) |")
    print("| ---: | --- | ---: | ---: |")
    for position, label in enumerate(sorted(means, key=means.get), start=1):
        print(f"| {position} | {label} | {means[label]:.4f} | {math.log10(means[label]):.4f} |")
    print()

print(f"Saved {OUTPUT.relative_to(ROOT)}")
