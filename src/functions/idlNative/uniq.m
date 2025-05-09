function out = uniq(array, idx)
    % UNIQ  Return indices of unique adjacent elements in an array.
    %   OUT = UNIQ(ARRAY) returns the indices of the last occurrence of each
    %   unique element in the sorted ARRAY.
    %
    %   OUT = UNIQ(ARRAY, IDX) assumes ARRAY(IDX) is sorted and returns indices
    %   into the original ARRAY corresponding to unique elements.

    if isscalar(array)
        out = 0;
        return
    end

    if nargin >= 2
        q = array(idx);
        shifted = [q(2:end); NaN];  % Shift left and append NaN
        diffs = q ~= shifted;
        indices = find(diffs);
        if ~isempty(indices)
            out = idx(indices);
        else
            out = idx(end);
        end
    else
        shifted = [array(2:end); NaN];  % Shift left and append NaN
        diffs = array ~= shifted;
        indices = find(diffs);
        if ~isempty(indices)
            out = indices;
        else
            out = length(array);
        end
    end
end
