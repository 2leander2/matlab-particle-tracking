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

    d = 5;
    [x1, x2] = bounds(features(1, :));
    [y1, y2] = bounds(features(2, :));
    [z1, z2] = bounds(features(3, :));

    f1 = [0; x1 + d; x2 - d];
    f2 = [1; y1 + d; y2 - d];
    f3 = [2; z1 + d; z2 - d];

    f = [f1'; f2'; f3'];
    f(1, 1) = 1;
    f(2, 1) = 2;
    f(3, 1) = 3;

    disp('testEclip.m: Running eclip');
    result = eclip(features, f);
    resultIdl = idlCall("eclip($1, $2, $3, $4)", true, false, features, f1, f2, f3);
    assert(isequal(result, resultIdl), 'testEclip: Test failed');
    disp('testEclip.m: Test passed');
end
