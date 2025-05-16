function testFeature3d()
    % TESTFEATURE3D  Test the feature3d function
    %
    %   TESTFEATURE3D() Tests the feature3d function with different
    %   parameters and compares the results with the IDL implementation.
    %

    dbstop if error;
    addpath(genpath('../functions'));

    % TODO add image generation function or use a different image for each
    % parameter set, maybe add parameter generation like in testBpass3d.m.
    % Maybe also change the way we compare the features.
    tiffStackRaw = '../../data/debug/images/timeseries_fewsteps/timeseries_fewsteps_t0001.tif';
    imageRaw = readVteyeTiff(tiffStackRaw);

    relTolerance = 0.02;
    minPercentMatch = 0.95;
    matchPositionsOnly = true;

    parameters(1) = struct('lobject', [1, 1, 1], 'lnoise', single([9.5, 9.5, 8]), ...
                           'diameter', [19.5, 19.5, 16],  'separation', [9.5, 9.5, 8], 'threshold', 0.25);
    parameters(2) = struct('lobject', [1, 1, 1], 'lnoise', [17, 17, 17], ...
                           'diameter', [17, 17, 17], 'separation', [5, 5, 2], 'threshold', 0.5);
    parameters(1) = struct('lobject', [2, 2, 2], 'lnoise', [70, 7, 1], ...
                           'diameter', [70, 7, 1],  'separation', [5, 5, 2], 'threshold', 0.5);

    for i = 1:length(parameters)
        disp(['testFeature3d.m: Testing with parameters: ', ...
              num2str(parameters(i).lobject), ', ', num2str(parameters(i).lnoise), ...
              ', ', num2str(parameters(i).diameter), ', ', num2str(parameters(i).separation)]);

        testParameters(imageRaw, ...
                       parameters(i).lnoise, parameters(i).lobject, ...
                       parameters(i).diameter, parameters(i).separation, parameters(i).threshold, ...
                       relTolerance, minPercentMatch, matchPositionsOnly);
    end
    disp("testFeature3d.m: All tests passed");
end

function testParameters(imageRaw, ...
                        lnoise, lobject, ...
                        diameter, separation, threshold, ...
                        relTolerance, minPercentMatch, matchPositionsOnly)

    imageBpassed = bpass3d(imageRaw, lobject, lnoise);
    features = feature3d(imageBpassed, diameter, 'separation', separation, 'threshold', threshold);
    featuresIdl = idlCall( ...
                          "feature3d($1, $2, separation = $3, threshold = $4)", true, false, ...
                          imageBpassed, diameter, separation, threshold ...
                         );
    [percentMatch, meanMinError] = ...
      compareFeatures(features, featuresIdl, relTolerance, matchPositionsOnly);
    assert(percentMatch >= minPercentMatch, ...
           'testFeature3d.m: Assert failed. Matching: %.2f%% with mean minimum error: %.2f%%\n', ...
           percentMatch * 100, meanMinError * 100);
    disp('testFeature3d.m: Test passed');
end
