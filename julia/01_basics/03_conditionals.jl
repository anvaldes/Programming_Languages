# Returns the sign of a number as text
function sign_name(x)
    if x > 0
        return "positive"
    elseif x < 0
        return "negative"
    else
        return "zero"
    end
end

println(" 3.5 is ", sign_name(3.5))
println("-2.0 is ", sign_name(-2.0))
println(" 0.0 is ", sign_name(0.0))

# Logical operators: && (and), || (or), ! (not)
n = 12
if n % 2 == 0 && n > 10
    println(n, " is even and greater than 10")
end

# Chained comparisons, like in Python
if 10 < n < 20
    println(n, " is between 10 and 20")
end

# Ternary operator: condition ? value_if_true : value_if_false
parity = iseven(n) ? "even" : "odd"
println("$n is $parity")