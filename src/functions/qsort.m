function [sortedArray, sortedIndices] = qsort(array, compareFunc)
    % QSORT Generalized quicksort with indices in MATLAB
    %   [sortedArray, sortedIndices] = QSORT(array, compareFunc) sorts the
    %   input 'array' using the comparison function handle 'compareFunc'
    %   and also returns the indices of the sorted elements.

    if nargin < 2
        error('Two input arguments required: array and compareFunc.');
    end

    if ~isa(compareFunc, 'function_handle')
        error('The second argument must be a function handle.');
    end

    [sortedArray, sortedIndices] = quicksortHelper(array, 1:numel(array), compareFunc);
end

function [array, indices] = quicksortHelper(array, indices, compareFunc)
    if numel(array) <= 1
        return;
    end

    pivot = array(1);

    lessIdx = arrayfun(@(x) compareFunc(x, pivot) < 0, array);
    equalIdx = arrayfun(@(x) compareFunc(x, pivot) == 0, array);
    greaterIdx = arrayfun(@(x) compareFunc(x, pivot) > 0, array);

    less = array(lessIdx);
    lessIndices = indices(lessIdx);

    equal = array(equalIdx);
    equalIndices = indices(equalIdx);

    greater = array(greaterIdx);
    greaterIndices = indices(greaterIdx);

    [less, lessIndices] = quicksortHelper(less, lessIndices, compareFunc);
    [greater, greaterIndices] = quicksortHelper(greater, greaterIndices, compareFunc);

    array = [less, equal, greater];
    indices = [lessIndices, equalIndices, greaterIndices];
end