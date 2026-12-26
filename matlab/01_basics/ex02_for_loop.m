function ex02_for_loop()
    % Ranges start:stop include both ends: 0, 1, 2, 3, 4
    fprintf('Counting: ');
    for i = 0:4
        fprintf('%d ', i);
    end
    fprintf('\n');

    % start:step:stop, the step goes in the middle
    fprintf('Countdown: ');
    for i = 10:-2:1
        fprintf('%d ', i);
    end
    fprintf('\n');

    % Visit each element: indices start at 1
    values = [1.5, 2.5, 3.0];
    total = 0;
    for k = 1:numel(values)
        total = total + values(k);
    end
    fprintf('Total: %g\n', total);

    % Built-in function: no loop needed
    fprintf('Total with sum: %g\n', sum(values));

    % for can also take each value directly
    for value = values
        fprintf('value = %g\n', value);
    end

    % Vectorized: the operation applies to the whole vector at once
    squares = (1:4) .^ 2;
    fprintf('Squares: %s\n', mat2str(squares));
end