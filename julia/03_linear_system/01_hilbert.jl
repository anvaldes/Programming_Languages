using LinearAlgebra
using Printf

# H(i, j) = 1 / (i + j - 1), because indices start at 1
hilbert(n) = [1.0 / (i + j - 1) for i in 1:n, j in 1:n]

# Gaussian elimination with partial pivoting, written by columns
function solve(A, b)
    n = size(A, 1)

    # Work on copies so the original data does not change
    A = copy(A)
    b = copy(b)

    # Step 1: make A upper triangular
    for k in 1:n
        # Use the largest value in column k as pivot
        pivot = k
        for i in (k + 1):n
            if abs(A[i, k]) > abs(A[pivot, k])
                pivot = i
            end
        end
        if A[pivot, k] == 0.0
            error("matrix is singular")
        end

        # Swap rows k and pivot
        if pivot != k
            for j in k:n
                A[k, j], A[pivot, j] = A[pivot, j], A[k, j]
            end
            b[k], b[pivot] = b[pivot], b[k]
        end

        # Store the factors in column k
        for i in (k + 1):n
            A[i, k] /= A[k, k]
            b[i] -= A[i, k] * b[k]
        end

        # Update the remaining columns
        for j in (k + 1):n
            for i in (k + 1):n
                A[i, j] -= A[i, k] * A[k, j]
            end
        end
    end

    # Step 2: back substitution, from the last column to the first
    for j in n:-1:1
        b[j] /= A[j, j]
        for i in 1:(j - 1)
            b[i] -= A[i, j] * b[j]
        end
    end
    return b
end

# Time several blocks and keep the best one, in microseconds
function time_solve(A, b)
    best = Inf
    for _ in 1:20
        seconds = @elapsed for _ in 1:100
            solve(A, b)
        end
        best = min(best, seconds / 100 * 1e6)
    end
    return best
end

function main()
    println("Julia (Gaussian elimination)")
    println(" n   relative error   time (us)")

    for n in 1:100
        A = hilbert(n)
        x_true = ones(n)
        b = A * x_true

        x = solve(A, b)
        relative_error = norm(x - x_true) / norm(x_true)
        @printf("%2d%17.2e%12.3f\n", n, relative_error, time_solve(A, b))
    end
end

main()