function [equalWithinTol, maxRelError] = compareWithTolerance(actual, expected, tolerance)
    if ~isequal(size(actual), size(expected))
        error('compareWithTolerance.m: Inputs must have the same dimensions');
    end
    if tolerance < 0
        error('compareWithTolerance.m: Tolerance must be non-negative');
    end
    relError = abs(actual - expected) ./ (abs(expected) + eps);
    equalWithinTol = all(relError(:) <= tolerance);
    maxRelError = max(relError(:));
end
