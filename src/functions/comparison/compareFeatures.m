function [percentMatch, meanMinError] = ...
    compareFeatures(actual, expected, relTolerance, matchPositionsOnly)
    actual(1:3, :) = actual(1:3, :) - 1; % Match IDL 0-based indexing
    if matchPositionsOnly
        actual = actual(1:3, :);
        expected = expected(1:3, :);
    end

    numToCompare = min(size(actual, 2), size(expected, 2));
    matches = 0;
    usedColumns = false(1, size(expected, 2));
    minErrors = zeros(1, numToCompare);

    for i = 1:size(actual, 2)
        diffs = abs(actual(:, i) - expected) ./ ...
                (abs(expected) + eps);

        colRelErrors = max(diffs, [], 1);

        [minError, bestMatchIdx] = min(colRelErrors);
        minErrors(i) = minError;

        if minError <= relTolerance && ~usedColumns(bestMatchIdx)
            matches = matches + 1;
            usedColumns(bestMatchIdx) = true;
        end
    end

    meanMinError = mean(minErrors);
    percentMatch = matches / numToCompare;
end
