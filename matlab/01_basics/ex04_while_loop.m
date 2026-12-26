function ex04_while_loop()
    % while: repeat as long as the condition is true
    n = 3;
    while n > 0
        fprintf('%d ', n);
        n = n - 1;
    end
    fprintf('liftoff!\n');

    % No do-while: loop forever and break at the end
    count = 10;
    while true
        fprintf('count = %d\n', count);
        count = count + 1;
        if count >= 10
            break;
        end
    end

    % No while-else: find_index returns [] (empty) if nothing is found
    values = [4, 8, 15, 16];
    for wanted = [15, 99]
        position = find_index(values, wanted);
        if isempty(position)
            fprintf('%d not found\n', wanted);
        else
            fprintf('%d found at index %d\n', wanted, position);
        end
    end

    % Built-in alternative: first position where the condition is true
    fprintf('find(values == 15, 1) = %d\n', find(values == 15, 1));
end

function position = find_index(values, wanted)
    position = [];
    k = 1;
    while k <= numel(values)
        if values(k) == wanted
            position = k;
            return;
        end
        k = k + 1;
    end
end