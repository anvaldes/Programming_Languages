# Short form: the last expression is returned automatically
square(x) = x * x

# Average of a list of numbers
function mean(values)
    if isempty(values)
        return 0.0
    end
    total = 0.0
    for value in values
        total += value
    end
    return total / length(values)
end

# Reassigning an argument does not change the original variable
function double_copy(x)
    x = 2 * x
    println("inside double_copy: ", x)
end

# The "!" warns that this function modifies its argument
function double_in_place!(values)
    for i in eachindex(values)
        values[i] *= 2
    end
end

# Default argument
scale(x, factor = 10.0) = factor * x

# Keyword argument: goes after the semicolon
power(x; exponent = 2) = x^exponent

# Returns two values at once
extremes(values) = (minimum(values), maximum(values))

println("square(3) = ", square(3))
println("square.([1, 2, 3]) = ", square.([1, 2, 3]))

a = 5.0
double_copy(a)
println("after double_copy: ", a)

values = [1.0, 2.0, 6.0]
println("mean = ", mean(values))
double_in_place!(values)
println("after double_in_place!: ", values)

println("scale(2) = ", scale(2))
println("scale(2, 3) = ", scale(2, 3))
println("power(3) = ", power(3))
println("power(3, exponent = 3) = ", power(3, exponent = 3))

lowest, highest = extremes(values)
println("lowest: ", lowest, ", highest: ", highest)