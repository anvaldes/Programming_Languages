function check_sizes(A, x)
    if size(A, 2) != length(x)
        throw(DimensionMismatch("columns of A must match length of x"))
    end
end

# Row by row: each y[i] is the dot product of row i and x
function multiply_by_rows(A, x)
    check_sizes(A, x)
    y = zeros(size(A, 1))
    for i in axes(A, 1)
        for j in axes(A, 2)
            y[i] += A[i, j] * x[j]
        end
    end
    return y
end

# Column by column: follows the order in which Julia stores the matrix
function multiply_by_columns(A, x)
    check_sizes(A, x)
    y = zeros(size(A, 1))
    for j in axes(A, 2)
        for i in axes(A, 1)
            y[i] += A[i, j] * x[j]
        end
    end
    return y
end

A = [1.0 2.0 3.0; 4.0 5.0 6.0]
x = [1.0, 2.0, 3.0]

# These first calls also compile both functions
println("by rows:    ", multiply_by_rows(A, x))
println("by columns: ", multiply_by_columns(A, x))
println("built-in:   ", A * x)

# Same operations, different memory access order
n = 4000
B = rand(n, n)
z = rand(n)

time_rows = minimum(@elapsed(multiply_by_rows(B, z)) for _ in 1:5)
time_columns = minimum(@elapsed(multiply_by_columns(B, z)) for _ in 1:5)

println("\nn = ", n)
println("by rows:    ", round(time_rows * 1000, digits = 2), " ms")
println("by columns: ", round(time_columns * 1000, digits = 2), " ms")