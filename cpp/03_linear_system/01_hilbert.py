import time

import numpy as np


def hilbert(n):
    """H(i, j) = 1 / (i + j + 1)"""
    i, j = np.indices((n, n))
    return 1.0 / (i + j + 1)


if __name__ == "__main__":
    repeats = 100
    print("Python (numpy.linalg.solve)")
    print(" n   relative error   time (us)   condition number")

    for n in range(1, 101):
        A = hilbert(n)
        x_true = np.ones(n)
        b = A @ x_true

        # One solve is too fast to measure, so we average many
        start = time.perf_counter()
        for _ in range(repeats):
            x = np.linalg.solve(A, b)
        elapsed = (time.perf_counter() - start) / repeats * 1e6

        error = np.linalg.norm(x - x_true) / np.linalg.norm(x_true)
        print(f"{n:2d}{error:17.2e}{elapsed:12.3f}{np.linalg.cond(A):19.2e}")