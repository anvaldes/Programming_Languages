# while: repeat as long as the condition is true
function countdown(n)
    while n > 0
        print(n, " ")
        n -= 1
    end
    println("liftoff!")
end

# Julia has no do-while: loop forever and break at the end
function run_at_least_once(counter)
    while true
        println("counter = ", counter)
        counter += 1
        if counter >= 10
            break
        end
    end
end

# Julia has no while-else: return as soon as the value is found
function find_index(values, target)
    i = 1
    while i <= length(values)
        if values[i] == target
            return i
        end
        i += 1
    end
    return nothing
end

countdown(3)
run_at_least_once(10)

values = [4, 8, 15, 16]
for target in [15, 99]
    index = find_index(values, target)
    if index === nothing
        println(target, " not found")
    else
        println(target, " found at index ", index)
    end
end