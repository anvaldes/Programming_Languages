% Vectorized: all terms from start to stop - 1 at once
function s = partial_sum(start, stop, h)
    x = ((start:stop - 1) + 0.5) * h;
    s = sum(4 ./ (1 + x .* x)) * h;
end
