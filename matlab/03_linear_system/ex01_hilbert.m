function ex01_hilbert()
    % A \ b warns when the matrix is nearly singular; we already know it is
    warning('off', 'Octave:singular-matrix');
    warning('off', 'MATLAB:nearlySingularMatrix');

    own_file = fopen('results/matlab.txt', 'w');
    lib_file = fopen('results/backslash.txt', 'w');
    fprintf(own_file, 'MATLAB/Octave (Gaussian elimination)\n n   relative error   time (us)\n');
    fprintf(lib_file, 'MATLAB/Octave (A \\ b)\n n   relative error   time (us)\n');
    fprintf(' n    own error     own (us)    A\\b error    A\\b (us)\n');

    for n = 1:100
        A = hilb(n);           % built-in Hilbert matrix
        x_true = ones(n, 1);
        b = A * x_true;

        x_own = solve(A, b);
        x_lib = A \ b;
        e_own = norm(x_own - x_true) / norm(x_true);
        e_lib = norm(x_lib - x_true) / norm(x_true);

        % Our solver is slower, so it gets fewer repetitions
        t_own = best_time(@() solve(A, b), 5, 20);
        t_lib = best_time(@() A \ b, 20, 100);

        fprintf(own_file, '%3d%17.2e%12.3f\n', n, e_own, t_own);
        fprintf(lib_file, '%3d%17.2e%12.3f\n', n, e_lib, t_lib);
        fprintf('%3d%13.2e%13.3f%13.2e%12.3f\n', n, e_own, t_own, e_lib, t_lib);
    end

    fclose(own_file);
    fclose(lib_file);
end

% Gaussian elimination with partial pivoting, written the MATLAB way:
% each step updates a whole block of the matrix at once
function x = solve(A, b)
    n = size(A, 1);

    % Step 1: make A upper triangular
    for k = 1:n
        % Position of the largest |A(i, k)| for i >= k
        [~, p] = max(abs(A(k:n, k)));
        p = p + k - 1;
        if A(p, k) == 0
            error('solve:singular', 'matrix is singular');
        end

        % Swap rows k and p
        A([k p], :) = A([p k], :);
        b([k p]) = b([p k]);

        % Update every row below k in one operation.
        % The ", 1" keeps empty selections as columns when k = n.
        rows = k + 1:n;
        factors = A(rows, k) / A(k, k);
        A(rows, k + 1:n) = A(rows, k + 1:n) - factors * A(k, k + 1:n);
        b(rows, 1) = b(rows, 1) - factors * b(k);
    end

    % Step 2: back substitution, one dot product per row
    x = zeros(n, 1);
    for i = n:-1:1
        x(i) = (b(i) - A(i, i + 1:n) * x(i + 1:n, 1)) / A(i, i);
    end
end

% Best of several blocks, in microseconds per call
function t = best_time(f, blocks, repeats)
    t = inf;
    for k = 1:blocks
        tic;
        for r = 1:repeats
            f();
        end
        t = min(t, toc / repeats * 1e6);
    end
end