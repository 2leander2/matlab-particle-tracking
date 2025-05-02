function [percentMatch, maxRelError] = ...
    compareFeatures(features, referenceFeatures, tolerance, epsilon)
    % COMPAREFEATURES Greedy relative-tolerance match of 3D features.
    %
    %   [isEqual, maxRelError] = compareFeatures(features, referenceFeatures, ...
    %       tolerance, epsilon)
    %
    %   Matches unordered 3xN feature matrices (e.g., [x; y; z] columns) using maximum
    %   relative error per feature. Each reference feature is matched at most once.
    %
    %   Inputs:
    %       features          - 3xN matrix of detected features
    %       referenceFeatures - 3xM matrix of ground-truth features
    %       tolerance         - Max relative error allowed per feature (e.g., 1e-4)
    %       epsilon           - Small value to avoid divide-by-zero (e.g., 1e-12)
    %
    %   Outputs:
    %       isEqual      - True if percent of matched features >= min threshold
    %       maxRelError  - Maximum relative error among matched features

    features(1:3, :) = features(1:3, :) - 1; % Match IDL 0-based indexing

    numToCompare = min(size(features, 2), size(referenceFeatures, 2));
    matches = 0;
    usedColumns = false(1, size(referenceFeatures, 2));
    maxRelError = 0;

    for i = 1:size(features, 2)
        diffs = abs(features(:, i) - referenceFeatures) ./ ...
                (abs(referenceFeatures) + epsilon);
        colRelErrors = max(diffs, [], 1);

        [minError, bestMatchIdx] = min(colRelErrors);

        if minError <= tolerance && ~usedColumns(bestMatchIdx)
            matches = matches + 1;
            usedColumns(bestMatchIdx) = true;
            maxRelError = max(maxRelError, minError);
        end
    end

    percentMatch = matches / numToCompare;
end
