import math
import time


def hilbert(n):
    """H(i, j) = 1 / (i + j + 1)"""
    return [[1.0 / (i + j + 1) for j in range(n)] for i in range(n)]


def multiply(A, x):
    """Compute A * x."""
    y = [0.0] * len(A)
    for i in range(len(A)):
        for j in range(len(x)):
            y[i] += A[i][j] * x[j]
    return y


def solve(A, b):
    """Gaussian elimination with partial pivoting."""
    n = len(A)

    # Work on copies so the original data does not change
    A = [row[:] for row in A]
    b = b[:]

    # Step 1: make A upper triangular
    for k in range(n):
        # Use the largest value in column k as pivot
        pivot = k
        for i in range(k + 1, n):
            if abs(A[i][k]) > abs(A[pivot][k]):
                pivot = i
        if A[pivot][k] == 0.0:
            raise ValueError("matrix is singular")
        A[k], A[pivot] = A[pivot], A[k]
        b[k], b[pivot] = b[pivot], b[k]

        # Create zeros below the pivot
        for i in range(k + 1, n):
            factor = A[i][k] / A[k][k]
            for j in range(k, n):
                A[i][j] -= factor * A[k][j]
            b[i] -= factor * b[k]

    # Step 2: back substitution, from the last row to the first
    x = [0.0] * n
    for i in range(n - 1, -1, -1):
        total = b[i]
        for j in range(i + 1, n):
            total -= A[i][j] * x[j]
        x[i] = total / A[i][i]
    return x


def relative_error(x, x_true):
    """||x - x_true|| / ||x_true||"""
    difference = 0.0
    reference = 0.0
    for i in range(len(x)):
        difference += (x[i] - x_true[i]) ** 2
        reference += x_true[i] ** 2
    return math.sqrt(difference / reference)


if __name__ == "__main__":
    repeats = 100
    print("Python (native Gaussian elimination)")
    print(" n   relative error   time (us)")

    for n in range(1, 101):
        A = hilbert(n)
        x_true = [1.0] * n
        b = multiply(A, x_true)

        # One solve is too fast to measure, so we average many
        start = time.perf_counter()
        for _ in range(repeats):
            x = solve(A, b)
        elapsed = (time.perf_counter() - start) / repeats * 1e6

        print(f"{n:2d}{relative_error(x, x_true):17.2e}{elapsed:12.3f}")