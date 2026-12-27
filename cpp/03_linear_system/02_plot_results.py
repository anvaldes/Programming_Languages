from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np

# Repository root: two folders above this file
ROOT = Path(__file__).resolve().parents[2]
OUTPUT = ROOT / "results"

# label, file (from the repository root), color, line style
# Solid: compiled. Dashed: compiled while running (JIT). Dotted: interpreted.
IMPLEMENTATIONS = [
    ("C++", "cpp/03_linear_system/results/cpp.txt", "#0072B2", "-"),
    ("C", "c/03_linear_system/results/c.txt", "#D55E00", "-"),
    ("Rust", "rust/03_linear_system/results/rust.txt", "#56B4E9", "-"),
    ("Fortran", "fortran/03_linear_system/results/fortran.txt", "#882255", "-"),
    ("Assembly", "assembly/03_linear_system/results/assembly.txt", "#999933", "-"),
    ("Julia", "julia/03_linear_system/results/julia.txt", "#CC79A7", "--"),
    ("Scala", "scala/03_linear_system/results/scala.txt", "#6A3D9A", "--"),
    ("MATLAB/Octave", "matlab/03_linear_system/results/matlab.txt", "#AA3377", ":"),
    ("Python (native)", "cpp/03_linear_system/results/native.txt", "#009E73", ":"),
    ("R", "r/03_linear_system/results/r.txt", "#EE3377", ":"),
    ("Java", "java/03_linear_system/results/java.txt", "#BB5566", "--"),
]

# Optimized libraries, drawn thicker so they stand out
LIBRARIES = [
    ("Fortran (LAPACK)", "fortran/03_linear_system/results/lapack.txt", "#44AA99", "-"),
    ("Python (NumPy)", "cpp/03_linear_system/results/numpy.txt", "#E69F00", "-"),
    ("MATLAB/Octave (A \\ b)", "matlab/03_linear_system/results/backslash.txt", "#BBCC33", "-"),
    ("R (solve)", "r/03_linear_system/results/r_solve.txt", "#117733", "-"),
]


def draw(ax_error, ax_time, series, linewidth):
    for label, relative_path, color, style in series:
        path = ROOT / relative_path
        if not path.exists():
            print(f"Skipping {label}: {relative_path} not found")
            continue

        # Skip the two header lines and read: n, relative error, time
        n, error, elapsed = np.loadtxt(
            path, skiprows=2, usecols=(0, 1, 2), unpack=True
        )
        error[error == 0] = np.nan  # zero cannot be drawn on a log scale

        ax_error.plot(n, error, style, color=color, linewidth=linewidth, label=label)
        ax_time.plot(n, elapsed, style, color=color, linewidth=linewidth, label=label)


fig, (ax_error, ax_time) = plt.subplots(1, 2, figsize=(16, 6.5))

draw(ax_error, ax_time, IMPLEMENTATIONS, linewidth=1.3)
draw(ax_error, ax_time, LIBRARIES, linewidth=2.5)

# Above this line the solution has no correct digits
limit = ax_error.axhline(1.0, color="gray", linestyle="--", linewidth=1)
ax_error.legend([limit], ["100% error"], loc="lower right")

ax_error.set_title("Relative error")
ax_error.set_ylabel("||x - x*|| / ||x*||")
ax_time.set_title("Execution time")
ax_time.set_ylabel("Time per solve (µs)")

for ax in (ax_error, ax_time):
    ax.set_yscale("log")
    ax.set_xlabel("Matrix size n")
    ax.grid(True, alpha=0.3)

# One shared legend outside the plots, so it covers no lines
handles, labels = ax_time.get_legend_handles_labels()
fig.legend(handles, labels, loc="center right", fontsize=9, frameon=False)

fig.suptitle("Solving Hx = b with the Hilbert matrix: all implementations")
fig.tight_layout(rect=(0, 0, 0.85, 1))

OUTPUT.mkdir(exist_ok=True)
fig.savefig(OUTPUT / "hilbert_all.png", dpi=200)
print("Saved results/hilbert_all.png")
plt.show()