function testFeature3d()
    % TESTFEATURE3D  Test the feature3d function
    %
    %   TESTFEATURE3D() Tests the feature3d function with different 
    %   parameters and compares the results with the IDL implementation.
    %
    %   Known errors: 
    %   -   Since MATLAB and IDL have indexing differences, we need to 
    %       account for that in a special way. Subtracting 1 from the x, 
    %       y, z after the feature3d call results in an error because of 
    %       implicit casting happening in the last few lines of 
    %       feature3d.m. There is no way to revert this casting, so we 
    %       need to compare within a certain tolerance.
    %   -   IDL has a native implementation of the bytscl function, which
    %       is used in the feature3d function. I've tried to replicate the
    %       bytscl function in MATLAB, but the results are not exactly the
    %       same.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/read_test.tif';

    lobject = [1, 1, 1];
    lnoise = [15, 15, 9];
    diameter = [15, 15, 9];
    separation = [5, 5, 2];
    threshold = 0.5;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    features = feature3d(imageBpassed, diameter, 'separation', separation, 'threshold', threshold);
    featuresIdl = idlCall( ...
        "feature3d($1, $2, separation = $3, threshold = $4)", ...
        "idl", "../functions/idl/idlCall.pro", false, imageBpassed, ...
        diameter, separation, threshold ...
    );

    compareFeatures(features, featuresIdl, 1e-2, 0.95, 1e-5);
    disp("testFeature3d.m: All tests passed");
end

function compareFeatures(features, featuresIdl, maxErrorTolerance, minPercentage, epsilon)
    features(1:3, :) = features(1:3, :) - 1;
    totalColumns = min(size(features, 2), size(featuresIdl, 2));
    matches = 0;

    usedColumns = false(1, size(featuresIdl, 2));

    for i = 1:size(features, 2)
        diffs = abs(features(1:3, i) - featuresIdl(1:3, :)) ./ (abs(featuresIdl(1:3, :)) + epsilon);
        colDiffs = max(diffs, [], 1); % Maximum relative difference for each column
        [minDiff, matchIdx] = min(colDiffs);
        if minDiff <= maxErrorTolerance && ~usedColumns(matchIdx)
            matches = matches + 1;
            usedColumns(matchIdx) = true;
        end
    end

    percentMatch = matches / totalColumns;

    assert(percentMatch >= minPercentage, ...
        'Comparison failed. Percentage of matching columns: %.2f%%, required minimum: %.2f%%', ...
        percentMatch * 100, minPercentage * 100);

    fprintf('Comparison passed. Percentage of matching columns: %.2f%%\n', percentMatch * 100);
end