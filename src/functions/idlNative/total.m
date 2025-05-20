function result = total(x, dim)
    % Mimics IDL's TOTAL function. Right now, this does not fix the sum
    % issues for large single precision numbers, but it is a start to make
    % sum more consistent with IDL. TODO: migrate other uses of sum to
    % this, add correct IDL type handling with keywords.

    if nargin < 2
        dim = 0;
    end

    inputType = class(x);
    if ismember(inputType, ["single", "uint8", "int8", "uint16", "int16", "uint32", "int32"])
        x = single(x);
    elseif ismember(inputType, ["double", "uint64", "int64"])
        x = double(x);
    else
        error('total.m: Unsupported data type: %s', inputType);
    end

    nDims = ndims(x);
    if dim == 0
        result = sum(x, "all");
        return
    else
        if dim > nDims
            error('total.m: Dimension exceeds number of dimensions in x.');
        end
        result = sum(x, dim);
        if nDims > 2
            result = squeeze(result);
        else
            result = result';
        end
    end
end
