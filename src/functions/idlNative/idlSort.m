function sorted = idlSort(unsorted)
    % This function is supposed to replicate IDL's sort function which
    % intern uses the qsort function. For now, we will just call the IDL
    % sort function directly. Similar to the bytscl function, I have tried
    % to implement the qsort function in MATLAB, but have not been able to
    % yet.

    % TEMPORARY WORKAROUND:

    % sorted = idlCall("sort($1)", false, false, unsorted);
    % return

    % ACTUAL IMPLEMENTATION:

    % TODO, for now:
    [~, sorted] = sort(unsorted);
    sorted = sorted - 1;
end
