function testPlotHist()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/tiff_stacks/001_T0.tif';
    cachedFeatures = '../../data/cached_features/001_T0.hdf5';

    lobject = [1, 1, 1];
    lnoise = [7.5, 7.5, 7.5];
    diameter = [8, 8, 12];
    separation = [4, 4, 6];
    threshold = 0.25;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    if isfile(cachedFeatures)
        fprintf('testPlotHist.m: Loading cached features\n');
        features = h5read(cachedFeatures, '/features');
    else
        fprintf('testPlotHist.m: Computing features\n');
        features = feature3d(imageBpassed, diameter, ...
                             'separation', separation, ...
                             'threshold', threshold);
        h5create(cachedFeatures, '/features', size(features));
        h5write(cachedFeatures, '/features', features);
    end

    % Adjust features for IDL indexing (x, y, z-coordinates)
    featuresIdl = features;
    featuresIdl(1:3, :) = featuresIdl(1:3, :) - 1;

    fprintf('testPlotHist.m: Running plotHist\n');
    % After testing, revert plot_hist to its original state. Also set
    % plotHist return to [data, coeff] to match plot_hist's original state.
    % This is just for testing.
    % We should also not have to transpose here, but since plot_hist 1:1
    % accuracy is not a high priority, we will just transpose the result.
    result = plotHist(features)';
    resultIdl = idlCall("plot_hist($1)", false, true, featuresIdl);

    [equalWithinTol, maxRelError] = compareWithTolerance(result, resultIdl, 0);
    assert(equalWithinTol, ['testPlotHist.m: Test failed. The two arrays are not equal. ' ...
                            'Max relative error: %.2f%%'], maxRelError * 100);
    fprintf('testPlotHist.m: Test passed\n');
end
