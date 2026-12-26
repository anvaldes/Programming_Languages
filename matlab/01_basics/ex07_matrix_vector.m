function ex07_matrix_vector()
    % Spaces or commas separate columns, semicolons separate rows
    A = [1 2 3; 4 5 6];
    x = [1; 2; 3];   % column vector

    fprintf('by rows:    %s\n', mat2str(multiply_by_rows(A, x)'));
    fprintf('by columns: %s\n', mat2str(multiply_by_columns(A, x)'));
    fprintf('A * x:      %s\n', mat2str((A * x)'));

    % Same result, very different speed
    n = 1000;
    B = rand(n, n);
    z = rand(n, 1);

    t_rows = best_time(@() multiply_by_rows(B, z));
    t_columns = best_time(@() multiply_by_columns(B, z));
    t_builtin = best_time(@() B * z);

    fprintf('\nn = %d\n', n);
    fprintf('loops by rows:    %10.3f ms\n', t_rows * 1000);
    fprintf('loops by columns: %10.3f ms\n', t_columns * 1000);
    fprintf('A * x (built-in): %10.3f ms\n', t_builtin * 1000);
end

% Each y(i) is the dot product of row i and x
function y = multiply_by_rows(A, x)
    [rows, cols] = size(A);
    if cols ~= numel(x)
        error('multiply:size', 'columns of A must match the length of x');
    end
    y = zeros(rows, 1);
    for i = 1:rows
        for j = 1:cols
            y(i) = y(i) + A(i, j) * x(j);
        end
    end
end

% Same operations, following the column order of memory
function y = multiply_by_columns(A, x)
    [rows, cols] = size(A);
    if cols ~= numel(x)
        error('multiply:size', 'columns of A must match the length of x');
    end
    y = zeros(rows, 1);
    for j = 1:cols
        for i = 1:rows
            y(i) = y(i) + A(i, j) * x(j);
        end
    end
end

% Best of 3 runs, in seconds
function t = best_time(f)
    t = inf;
    for k = 1:3
        tic;
        f();
        t = min(t, toc);
    end
end