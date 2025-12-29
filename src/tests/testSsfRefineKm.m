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

    result(1:3, :) = result(1:3, :) - 1;
    resultIdl(1:3, :) = resultIdl(1:3, :) - 1;

    tolerance = 1e-3;
    maxDiff = max(abs(result(:) - resultIdl(:)));
    assert(maxDiff < tolerance, ...
           'testSsfRefineKm.m: Test failed. Max difference: %g', maxDiff);
    disp('testSsfRefineKm.m: Test passed');
end

