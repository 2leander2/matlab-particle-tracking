function is_mono = monotonic(array, condition)
% MONOTONIC Checks if array is monotonic.
%   is_mono = monotonic(array, [condition])

    if nargin < 2
        condition = [];
    end
    
    n = length(array);
    if n < 2
        is_mono = true;
        return;
    end

    % Change from decreasing to increasing logic
    increasing = array(end) > array(1);
    
    if ~increasing
        array = -array;
    end
    
    % Difference between consecutive elements
    array_difference = diff(array);
    
    if ~isempty(condition)
        m = max(array_difference) * condition;
        % Check if any difference is <= 0 AND magnitude >= m
        % IDL: where(array_difference le 0 and abs(array_difference) ge m)
        
        n_decreasing = sum(array_difference <= 0 & abs(array_difference) >= m);
        is_mono = (n_decreasing == 0);
    else
        n_decreasing = sum(array_difference <= 0);
        is_mono = (n_decreasing == 0);
    end
end