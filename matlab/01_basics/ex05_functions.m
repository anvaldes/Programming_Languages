function ex05_functions()
    fprintf('square(3) = %g\n', square(3));
    fprintf('square([1 2 3]) = %s\n', mat2str(square([1 2 3])));

    % Arguments are copies: changing x inside does not change a
    a = 5;
    double_copy(a);
    fprintf('after double_copy: %g\n', a);

    % To change a, assign the returned value back to it
    a = doubled(a);
    fprintf('after a = doubled(a): %g\n', a);

    values = [1, 2, 6];
    fprintf('mean = %g\n', my_mean(values));

    % Several outputs: ask for as many as you need
    [lowest, highest] = min_max(values);
    fprintf('lowest: %g, highest: %g\n', lowest, highest);
    first_only = min_max(values);
    fprintf('only the first output: %g\n', first_only);

    % Optional argument
    fprintf('scaled(2) = %g\n', scaled(2));
    fprintf('scaled(2, 3) = %g\n', scaled(2, 3));

    % Anonymous functions and function handles
    plus_one = @(x) x + 1;
    fprintf('plus_one(4) = %g\n', plus_one(4));
    fprintf('apply_twice(@square, 3) = %g\n', apply_twice(@square, 3));
end

function y = square(x)
    y = x .^ 2;   % .^ makes it work on vectors too
end

function y = my_mean(values)
    if isempty(values)
        y = 0;
    else
        y = sum(values) / numel(values);
    end
end

function double_copy(x)
    x = 2 * x;
    fprintf('inside double_copy: %g\n', x);
end

function y = doubled(x)
    y = 2 * x;
end

function [lowest, highest] = min_max(values)
    lowest = min(values);
    highest = max(values);
end

function y = scaled(x, factor)
    % nargin: number of arguments the caller actually passed
    if nargin < 2
        factor = 10;
    end
    y = factor * x;
end

function y = apply_twice(f, x)
    y = f(f(x));
end