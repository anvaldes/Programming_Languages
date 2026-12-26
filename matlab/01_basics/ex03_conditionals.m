function ex03_conditionals()
    % if / elseif / else
    fprintf(' 3.5 is %s\n', sign_name(3.5));
    fprintf('-2.0 is %s\n', sign_name(-2.0));
    fprintf(' 0.0 is %s\n', sign_name(0.0));

    % Logical operators: && (and), || (or), ~ (not)
    n = 12;
    if mod(n, 2) == 0 && n > 10
        fprintf('%d is even and greater than 10\n', n);
    end

    % No ternary operator: a short if / else is used instead
    if mod(n, 2) == 0
        parity = 'even';
    else
        parity = 'odd';
    end
    fprintf('%d is %s\n', n, parity);

    % switch compares one value against several cases, also text
    for day = {'Saturday', 'Monday'}
        switch day{1}
            case {'Saturday', 'Sunday'}
                fprintf('%s is a weekend day\n', day{1});
            otherwise
                fprintf('%s is a weekday\n', day{1});
        end
    end

    % Logical indexing: a condition applied to a whole vector
    values = [-2, 5, 0, 8, -1];
    is_positive = values > 0;
    fprintf('values > 0:  %s\n', mat2str(is_positive));
    fprintf('positives:   %s\n', mat2str(values(is_positive)));
    fprintf('count:       %d\n', sum(is_positive));
end

function name = sign_name(x)
    if x > 0
        name = 'positive';
    elseif x < 0
        name = 'negative';
    else
        name = 'zero';
    end
end