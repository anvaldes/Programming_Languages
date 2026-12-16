import Base: +, length, show

# A struct only stores data: functions are defined outside
struct MyVector
    data::Vector{Float64}
end

# Extend existing Julia functions to work with our type
length(v::MyVector) = length(v.data)
show(io::IO, v::MyVector) = print(io, "MyVector", v.data)

function check_same_size(a::MyVector, b::MyVector)
    if length(a) != length(b)
        throw(DimensionMismatch("vectors must have the same size"))
    end
end

# Defines what a + b means
function +(a::MyVector, b::MyVector)
    check_same_size(a, b)
    return MyVector(a.data .+ b.data)
end

function dot(a::MyVector, b::MyVector)
    check_same_size(a, b)
    total = 0.0
    for i in eachindex(a.data)
        total += a.data[i] * b.data[i]
    end
    return total
end

norm(v::MyVector) = sqrt(dot(v, v))

function scale!(v::MyVector, factor)
    v.data .*= factor
end

# Multiple dispatch: same function name, different types
abstract type Shape end

struct Circle <: Shape
    radius::Float64
end

struct Rectangle <: Shape
    width::Float64
    height::Float64
end

area(c::Circle) = pi * c.radius^2
area(r::Rectangle) = r.width * r.height

a = MyVector([3.0, 4.0])
b = MyVector([1.0, 2.0])

println("a + b = ", a + b)
println("a . b = ", dot(a, b))
println("norm of a = ", norm(a))
scale!(a, 2.0)
println("a after scale! = ", a)

for shape in [Circle(1.0), Rectangle(2.0, 3.0)]
    println(typeof(shape), " area: ", round(area(shape), digits = 2))
end

# Errors can be caught, like try/except in Python
try
    a + MyVector([1.0, 2.0, 3.0])
catch err
    if err isa DimensionMismatch
        println("Error: ", err.msg)
    else
        rethrow()
    end
end