function [result, wherevar, count] = eclip(data, clip, varargin)
    p = inputParser;
    addParameter(p, 'invert', false);
    addParameter(p, 'old', false);
    addParameter(p, 'wherevar', false);
    parse(p, varargin{:});
    invert = p.Results.invert;
    old = p.Results.old;
    wherevar_flag = p.Results.wherevar;

    nCols = size(data, 2);
    keep = true(1, nCols);

    for i = 1:size(clip, 1)
        f = clip(i, :);
        if length(f) ~= 3
            error('eclip.m: Clip must be vector of 3-element vectors');
        end
        mask = data(f(1), :) >= f(2) & data(f(1), :) <= f(3);
        if all(~mask) && old
            continue
        elseif all(~mask)
            keep(:) = false;
            break
        end
        keep = keep & mask;
    end

    if invert
        keep = ~keep;
    end

    if wherevar_flag
        if any(keep)
            wherevar = 1:nCols;
            wherevar = wherevar(keep);
        else
            wherevar = -1;
        end
        result = wherevar;
    else
        wherevar = [];
        if any(keep)
            result = data(:, keep);
        else
            result = -1 * ones(size(data, 1), 1);
        end
    end

    if nargout > 2
        count = sum(keep);
    elseif nargout > 1 && ~wherevar_flag
        count = sum(keep);
    end
end
