function testFover3d()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/debug/images/001_T0.tif';
    cachedFeatures = '../../data/debug/test_cache/001_T0.hdf5';

    lobject = [1, 1, 1];
    lnoise = [7.5, 7.5, 7.5];
    diameter = [8, 8, 12];
    separation = [4, 4, 6];
    threshold = 0.25;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    if isfile(cachedFeatures)
        disp('testFover3d.m: Loading cached features');
        features = h5read(cachedFeatures, '/features');
    else
        disp('testFover3d.m: Computing features');
        features = feature3d(imageBpassed, diameter, ...
                             'separation', separation, ...
                             'threshold', threshold);
        h5create(cachedFeatures, '/features', size(features));
        h5write(cachedFeatures, '/features', features);
    end

    % Adjust features for IDL indexing (x, y, z-coordinates)
    featuresIdl = features;
    featuresIdl(1:3, :) = featuresIdl(1:3, :) - 1;

    disp('testFover3d.m: Running fover3d');
    result = fover3d(bytscl(imageRaw), features);
    resultIdl = idlCall("fover3d($1, $2)", false, true, bytscl(imageRaw), featuresIdl);
    assert(isequal(result, resultIdl), 'testFover3d: Test failed');
    disp('testFover3d.m: Test passed');
end
