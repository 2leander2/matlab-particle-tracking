function testFeature3d()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    lobject = [1, 1, 1];
    lnoise = [15, 15, 9];
    extent = [15, 15, 9];
    separation = [5, 5, 2];
    threshold = 0.5;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    features = feature3d(imageBpassed, extent, separation, 0, threshold);
    featuresIdl = idlCall("feature3d($1, $2, separation = $3, threshold = $4)", "idl", "../functions/idl/idlCall.pro", imageBpassed, extent, separation, threshold);

    relTolerance = 0.1;
    epsilon = 2;

    desc = sprintf('tol=%.1f%%, eps=%.1e', ...
        relTolerance, epsilon);
    
    % assert(isequal(features, featuresIdl));
    assert3dImagesEqual(features, featuresIdl, desc, relTolerance, epsilon, true);
    disp("testFeature3d.m: All tests passed");
end