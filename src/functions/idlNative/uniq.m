function uniqueIdx = uniq(array, idx)
    if isscalar(array)
        uniqueIdx = 1;
        return
    end

    if nargin >= 2
        q = array(idx);
        indices = find(q ~= circshift(q, -1));
        count = numel(indices);
        if count > 0
            uniqueIdx = idx(indices);
        else
            uniqueIdx = numel(q) - 1;
        end
    else
        indices = find(array ~= circshift(array, -1));
        count = numel(indices);
        if count > 0
            uniqueIdx = indices;
        else
            uniqueIdx = numel(array) - 1;
        end
    end
end
