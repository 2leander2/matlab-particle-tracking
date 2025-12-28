function testFover3d()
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
        disp('testFover3d.m: Loading cached features');
        features = load(cachedFeatures).data;
    else
        disp('testEclip.m: Computing features');
        features = feature3d(imageBpassed, diameter, ...
                             'separation', separation, ...
                             'threshold', threshold);
        data = features;
        save(cachedFeatures, "data");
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
