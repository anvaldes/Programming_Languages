import matplotlib.pyplot as plt
import numpy as np

SERIES = [
    ("C++", "results/cpp.txt", "#0072B2"),
    ("Python (NumPy)", "results/numpy.txt", "#E69F00"),
    ("Python (native)", "results/native.txt", "#009E73"),
    ("Julia", "../../julia/03_linear_system/results/julia.txt", "#CC79A7"),
    ("C", "../../c/03_linear_system/results/c.txt", "#D55E00"),
    ("Rust", "../../rust/03_linear_system/results/rust.txt", "#56B4E9"),
    ("Scala", "../../scala/03_linear_system/results/scala.txt", "#6A3D9A"),
    ("Assembly", "../../assembly/03_linear_system/results/assembly.txt", "#999933"),
    ("Fortran", "../../fortran/03_linear_system/results/fortran.txt", "#882255"),
    ("Fortran (LAPACK)", "../../fortran/03_linear_system/results/lapack.txt", "#44AA99"),
]

fig, (ax_error, ax_time) = plt.subplots(1, 2, figsize=(13, 5))

for label, path, color in SERIES:
    # Skip the two header lines and read: n, relative error, time
    n, error, elapsed = np.loadtxt(
        path, skiprows=2, usecols=(0, 1, 2), unpack=True
    )

    # Zero cannot be drawn on a logarithmic scale
    error[error == 0] = np.nan

    ax_error.plot(n, error, label=label, color=color, linewidth=1.5)
    ax_time.plot(n, elapsed, label=label, color=color, linewidth=1.5)

# Above this line the solution has no correct digits
ax_error.axhline(1.0, color="gray", linestyle="--", linewidth=1,
                 label="100% error")

ax_error.set_title("Relative error")
ax_error.set_ylabel("||x - x*|| / ||x*||")

ax_time.set_title("Execution time")
ax_time.set_ylabel("Time per solve (µs)")

for ax in (ax_error, ax_time):
    ax.set_yscale("log")
    ax.set_xlabel("Matrix size n")
    ax.grid(True, alpha=0.3)
    ax.legend()

fig.suptitle("Solving Hx = b with the Hilbert matrix")
fig.tight_layout()
fig.savefig("results/hilbert_comparison.png", dpi=200)
plt.show()