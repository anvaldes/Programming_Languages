function ex01_threads()
    n = 50e6;
    h = 1 / n;

    % The sum is split into chunks of 5 million terms
    chunk = 5e6;
    starts = 0:chunk:(n - chunk);
    stops = starts + chunk;
    f = @(a, b) partial_sum(a, b, h);

    fprintf('MATLAB/Octave, n = %d\n', n);

    % 1) Plain loop: too slow for all terms, so we time 1/100 and scale up
    tic;
    pi_loop = loop_sum(0, n / 100, 100 / n);
    t_loop = toc * 100;
    fprintf('loop (estimated):  pi: %.8f  time: %8.4f s\n', pi_loop, t_loop);

    % 2) Vectorized, one process: each chunk is computed with no loop
    best = inf;
    for r = 1:3
        tic;
        pi_vec = sum(arrayfun(f, starts, stops));
        best = min(best, toc);
    end
    fprintf('vectorized:        pi: %.8f  time: %8.4f s\n', pi_vec, best);

    % 3) Vectorized and split among several processes
    try
        pkg load parallel
    catch
        fprintf('\nParallel package not found. Install it with:\n');
        fprintf('  pkg install -forge struct\n  pkg install -forge parallel\n');
        return;
    end

    for workers = [1, 2, 4, 8]
        best = inf;
        for r = 1:3
            tic;
            parts = parcellfun(workers, f, num2cell(starts), num2cell(stops), ...
                               'VerboseLevel', 0);
            best = min(best, toc);
        end
        fprintf('workers: %d          pi: %.8f  time: %8.4f s\n', ...
                workers, sum(parts), best);
    end
end

% Loop version, one term at a time
function s = loop_sum(start, stop, h)
    s = 0;
    for i = start:stop - 1
        x = (i + 0.5) * h;
        s = s + 4 / (1 + x * x);
    end
    s = s * h;
end