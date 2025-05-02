function testFover3d()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/001_T0.tif';
    cachedFeatures = '../../data/cached_features/001_T0.hdf5';

    lobject = [1, 1, 1];
    lnoise = [7.5, 7.5, 7.5];
    diameter = [8, 8, 12];
    separation = [4, 4, 6];
    threshold = 0.25;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    if isfile(cachedFeatures)
        fprintf('testFover3d.m: Loading cached features\n');
        features = h5read(cachedFeatures, '/features');
    else
        fprintf('testFover3d.m: Computing features\n');
        features = feature3d(imageBpassed, diameter, ...
                             'separation', separation, ...
                             'threshold', threshold);
        h5create(cachedFeatures, '/features', size(features));
        h5write(cachedFeatures, '/features', features);
    end

    % Adjust features for IDL indexing (x, y, z-coordinates)
    featuresIdl = features;
    featuresIdl(1:3, :) = featuresIdl(1:3, :) - 1;

    fprintf('testFover3d.m: Running fover3d\n');
    result = fover3d(idlBytscl(imageRaw), features);
    resultIdl = idlCall( ...
                        "fover3d($1, $2)", ...
                        "idl", "../functions/idl/idlCall.pro", ...
                        true, idlBytscl(imageRaw), featuresIdl);
    assert(isequal(result, resultIdl), 'testFover3d: Test failed');
    fprintf('testFover3d.m: Test passed\n');
end
