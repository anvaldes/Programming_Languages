function ex01_sum()
    % Entry point: this function must have the same name as the file

    fprintf('add_integers(2, 3) = %d\n', add_integers(int32(2), int32(3)));
    fprintf('add(2, 3)          = %g\n', add(2, 3));
    fprintf('add(1.5, 2.2)      = %g\n', add(1.5, 2.2));
    fprintf('add([1 2], [3 4])  = [%g %g]\n', add([1 2], [3 4]));
end

function c = add_integers(a, b)
    % MATLAB does not check types, so we check them by hand
    if ~isinteger(a) || ~isinteger(b)
        error('add_integers:type', 'inputs must be integers');
    end
    c = a + b;
end

function c = add(a, b)
    % No types: works with numbers, vectors and matrices
    c = a + b;
end