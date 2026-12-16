import time
from concurrent.futures import ProcessPoolExecutor


def partial_sum(start, end, h):
    """Add the terms from start to end (end not included)."""
    total = 0.0
    for i in range(start, end):
        x = (i + 0.5) * h
        total += 4.0 / (1.0 + x * x)
    return total * h


def compute_pi(n, num_workers):
    """Approximate pi by splitting the sum among several processes."""
    h = 1.0 / n
    starts = [n * w // num_workers for w in range(num_workers)]
    ends = [n * (w + 1) // num_workers for w in range(num_workers)]

    with ProcessPoolExecutor(max_workers=num_workers) as pool:
        return sum(pool.map(partial_sum, starts, ends, [h] * num_workers))


if __name__ == "__main__":
    n = 50_000_000
    print(f"Python, n = {n}")

    for num_workers in (1, 2, 4, 8):
        start = time.perf_counter()
        pi = compute_pi(n, num_workers)
        seconds = time.perf_counter() - start
        print(f"workers: {num_workers}  pi: {pi:.8f}  time: {seconds:.4f} s")