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

    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    lobject = [1, 1, 1];
    lnoise = [15, 15, 9];
    diameter = [15, 15, 9];
    separation = [5, 5, 2];
    threshold = 0.5;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    features = feature3d(imageBpassed, diameter, separation, 0, threshold);
    featuresIdl = idlCall( ...
        "feature3d($1, $2, separation = $3, threshold = $4)", ...
        "idl", "../functions/idl/idlCall.pro", imageBpassed, ...
        diameter, separation, threshold ...
    );
    
    features = sort(features);
    featuresIdl = sort(featuresIdl);

    c = setdiff(features, featuresIdl);
    assert(isequal(features, featuresIdl));
    % compareFeatures(features, featuresIdl, 1e-4);
    disp("testFeature3d.m: All tests passed");
end

function compareFeatures(features, featuresIdl, maxErrorTolerance)
    % Reduce expected error
    features(1:3, :) = features(1:3, :) - 1;
    % Sort along the x-axis
    [~, idx] = sort(features(1, :));
    features = features(:, idx);
    [~, idx] = sort(featuresIdl(1, :));
    featuresIdl = featuresIdl(:, idx);

    diff = abs(features - featuresIdl);
    maxDiff = max(diff(:));
    assert(maxDiff < maxErrorTolerance, ...
           'testFeature3d.m: Comparison failed. Max diff: %f', maxDiff);
    fprintf('testFeature3d.m: Comparison passed.\n');
end