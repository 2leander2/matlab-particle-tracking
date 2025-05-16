function testEclip()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = ...
      '../../data/debug/images/timeseries_fewsteps/timeseries_fewsteps_t0001.tif';
    cachedFeatures = ...
      '../../data/debug/test_cache/timeseries_fewsteps_t0001.mat';

    lobject = [1, 1, 1];
    lnoise = [7.5, 7.5, 7.5];
    diameter = [8, 8, 12];
    separation = [4, 4, 6];
    threshold = 0.25;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    if isfile(cachedFeatures)
        disp('testEclip.m: Loading cached features');
        features = load(cachedFeatures).features;
    else
        disp('testEclip.m: Computing features');
        features = feature3d(imageBpassed, diameter, ...
                             'separation', separation, ...
                             'threshold', threshold);
        save(cachedFeatures, 'features');
    end

    % Adjust features for IDL indexing (x, y, z-coordinates)
    featuresIdl = features;
    featuresIdl(1:3, :) = featuresIdl(1:3, :) - 1;

    imageSize = size(imageRaw);
    % TODO: NEEDS FIXING
    f1 = [0; single(ceil(diameter(1) / 2)); imageSize(1) - 1 - single(ceil(diameter(1) / 2))];
    f2 = [1; single(ceil(diameter(2) / 2)); imageSize(2) - 1 - single(ceil(diameter(2) / 2))];
    f3 = [2; single(ceil(diameter(3) / 2)); imageSize(3) - 1 - single(ceil(diameter(3) / 2))];

    disp('testEclip.m: Running eclip');
    result = eclip(features, f1, f2, f3);
    resultIdl = idlCall("eclip($1, $2, $3, $4)", true, false, featuresIdl, f1, f2, f3);
    assert(isequal(result, resultIdl), 'testEclip: Test failed');
    disp('testEclip.m: Test passed');
end
