function assertEqualWithTolerance(actual, expected, tolerance)
    if ~isequal(size(actual), size(expected))
        error('Inputs must have the same dimensions');
    end
    if tolerance < 0
        error('Tolerance must be non-negative');
    end
    relError = abs(actual - expected) ./ (abs(expected) + eps);
    assert(all(relError(:) <= tolerance), ...
           ['assertEqualWithTolerance.m: Assert failed. ' ...
            'Relative error exceeds tolerance: %f\n'], ...
           max(relError(:)));
end
