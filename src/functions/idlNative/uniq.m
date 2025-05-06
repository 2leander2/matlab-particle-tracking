function output = uniq(input)
    if any(diff(input) < 0)
        warning("IDL's uniq function expects a sorted array." + ...
                "The input is not sorted so behavior may be unexpected.");
    end
    [~, ia] = unique(flip(input), 'stable');
    output = numel(input) - ia + 1;
    output = sort(output);
end
