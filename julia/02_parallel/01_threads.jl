using Printf

# Adds the terms from start to stop (stop not included)
function partial_sum(start, stop, h)
    total = 0.0
    for i in start:(stop - 1)
        x = (i + 0.5) * h
        total += 4.0 / (1.0 + x * x)
    end
    return total * h
end

# Approximates pi by splitting the sum among several tasks
function compute_pi(n, num_workers)
    h = 1.0 / n
    tasks = map(0:(num_workers - 1)) do w
        start = n * w ÷ num_workers
        stop = n * (w + 1) ÷ num_workers
        Threads.@spawn partial_sum(start, stop, h)
    end
    return sum(fetch.(tasks))
end

function main()
    n = 50_000_000
    println("Julia, n = ", n, ", threads available: ", Threads.nthreads())

    # First call compiles the functions, so it is not measured
    compute_pi(1000, 2)

    for num_workers in [1, 2, 4, 8]
        pi_value = 0.0
        best = Inf

        # Repeat and keep the best time to reduce noise
        for _ in 1:5
            seconds = @elapsed pi_value = compute_pi(n, num_workers)
            best = min(best, seconds)
        end

        @printf("workers: %d  pi: %.8f  time: %.4f s\n", num_workers, pi_value, best)
    end
end

main()