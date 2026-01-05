function testSsfRefineKm()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = ...
        '../../dummy_experiment/images/timeseries_fewsteps_t0001.tif';
    cachedFeatures = ...
        '../../dummy_experiment/features/timeseries_fewsteps_t0001.mat';

    lobject = [1, 1, 1];
    lnoise = [7.5, 7.5, 7.5];
    diameter = [8, 8, 12];
    separation = [4, 4, 6];
    threshold = 0.25;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    if isfile(cachedFeatures)
        disp('testSsfRefineKm.m: Loading cached features');
        features = load(cachedFeatures).features;
    else
        disp('testSsfRefineKm.m: Computing features');
        features = feature3d(imageBpassed, diameter, ...
                             'separation', separation, ...
                             'threshold', threshold);
        save(cachedFeatures, 'features');
    end

    extent = [15, 15, 13];
    sigma = 1;
    precision = 10;

    % Add ID to features to track them
    features(8, :) = 1:size(features, 2);

    % Use a subset of features to avoid IDL crash on specific particles
    % The crash happens around particle 3300, so taking first 1000 is safe
    features = features(:, 1:1000);

    featuresIdl = features;
    featuresIdl(1:3, :) = featuresIdl(1:3, :) - 1;

    imageRawIdl = imageRaw;
    if max(imageRawIdl(:)) > 255
        imageRawIdl = ((imageRawIdl - min(imageRawIdl(:))) / ...
                       (max(imageRawIdl(:)) - min(imageRawIdl(:)))) * 255;
    end

    disp('testSsfRefineKm.m: Running ssfRefineKm');
    result = ssfRefineKm(imageRaw, features, extent, ...
                         'sigma', sigma, 'precision', precision);
    resultIdl = idlCall("ssf_refine_km($1, $2, $3, sigma=$4, precision=$5)", ...
                        true, false, imageRawIdl, featuresIdl, extent, sigma, precision);

    fprintf('Size of result: %s\n', mat2str(size(result)));
    fprintf('Size of resultIdl: %s\n', mat2str(size(resultIdl)));

    % Match results by ID (row 12)
    idRow = 12;
    [~, idxResult, idxIdl] = intersect(result(idRow, :), resultIdl(idRow, :));
    result = result(:, idxResult);
    resultIdl = resultIdl(:, idxIdl);

    fprintf('Matched %d particles\n', size(result, 2));

    result(1:3, :) = result(1:3, :) - 1;
    % resultIdl is already 0-based from IDL

    diffs = abs(result - resultIdl);
    maxDiffs = max(diffs, [], 2);

    tolerance = 3.5;
    maxDiffCoords = max(maxDiffs(1:3));

    if maxDiffCoords < tolerance
        fprintf('testSsfRefineKm.m: Max difference in coords (%g) is within tolerance (%g)\n', maxDiffCoords, tolerance);
    else
        error('testSsfRefineKm.m: Test failed. Max difference in coords: %g', maxDiffCoords);
    end

    medianDiffCoords = max(median(diffs(1:3, :), 2));
    if medianDiffCoords < 1.0
        fprintf('testSsfRefineKm.m: Median difference in coords (%g) is acceptable (< 1.0)\n', medianDiffCoords);
    else
        warning('testSsfRefineKm.m: Median difference in coords (%g) is high', medianDiffCoords);
    end

    disp('testSsfRefineKm.m: Test passed');
end
