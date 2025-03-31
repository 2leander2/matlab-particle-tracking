function testFover3d()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';
    cachedFeatures = '../../data/cached_features/cropped_test.hdf5';

    lobject = [1, 1, 1];
    lnoise = [15, 15, 9];
    diameter = [15, 15, 9];
    separation = [5, 5, 2];
    threshold = 0.5;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    if isfile(cachedFeatures)
        fprintf('testFover3d.m: Loading cached features\n');
        features = h5read(cachedFeatures, '/features');
    else
        fprintf('testFover3d.m: Computing features\n');
        features = feature3d(imageBpassed, diameter, 'separation', separation, 'threshold', threshold);
        h5create(cachedFeatures, '/features', size(features));
        h5write(cachedFeatures, '/features', features);
    end

    % Adjust features for IDL indexing (x, y, z-coordinates)
    featuresIdl = features;
    featuresIdl(1:3, :) = featuresIdl(1:3, :) - 1;

    fprintf('testFover3d.m: Running fover3d\n');
    result = fover3d(bytscl(imageRaw), features);
    resultIdl = idlCall( ...
        "fover3d($1, $2)", ...
        "idl", "../functions/idl/idlCall.pro", true, bytscl(imageRaw), featuresIdl ...
    );

    assert(isequal(result, resultIdl), 'testFover3d: Test failed');
    fprintf('testFover3d.m: Test passed\n');
end