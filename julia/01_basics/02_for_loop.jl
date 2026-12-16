# Classic counting loop: 0:4 includes both ends
print("Counting: ")
for i in 0:4
    print(i, " ")
end
println()

# Custom step: start:step:stop
print("Countdown: ")
for i in 10:-2:1
    print(i, " ")
end
println()

# Visit each element directly
function total_sum(values)
    total = 0.0
    for value in values
        total += value
    end
    return total
end

values = [1.5, 2.5, 3.0]
println("Total: ", total_sum(values))

# Index and value at the same time: indices start at 1
for (i, value) in enumerate(values)
    println("values[", i, "] = ", value)
end