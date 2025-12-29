function isMonotonic = monotonic(array, varargin)
    p = inputParser;
    addParameter(p, 'condition', []);
    parse(p, varargin{:});
    condition = p.Results.condition;

    increasing = array(end) > array(1);
    if ~increasing
        array = -array;
    end

    arrayDifference = array(2:end) - array(1:end - 1);

    if ~isempty(condition)
        m = max(arrayDifference) * condition;
        res = find(arrayDifference <= 0 & abs(arrayDifference) >= m);
        isMonotonic = isempty(res);
    else
        res = find(arrayDifference <= 0);
        isMonotonic = isempty(res);
    end
end

