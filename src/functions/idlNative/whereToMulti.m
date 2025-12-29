function [col, row, frame] = whereToMulti(array, indices)
    s = size(array);
    nCol = s(1);
    indices = double(indices);
    col = idlFix(mod(indices, nCol));

    if numel(s) == 2
        row = idlFix(floor(indices / nCol));
        frame = [];
    elseif numel(s) == 3
        nRow = s(2);
        row = idlFix(mod(floor(indices / nCol), nRow));
        frame = idlFix(floor(indices / (nRow * nCol)));
    else
        col = 0;
        row = 0;
        frame = 0;
        warning('whereToMulti.m: Array not a vector or matrix.');
    end
end

