# Typed version: only accepts integers
function add_integers(a::Int, b::Int)
    return a + b
end

# Generic version: works with any type that supports +
add(a, b) = a + b

println("add_integers(2, 3) = ", add_integers(2, 3))
println("add(2, 3)          = ", add(2, 3))
println("add(1.5, 2.2)      = ", add(1.5, 2.2))
println("add(2, 3.5)        = ", add(2, 3.5))