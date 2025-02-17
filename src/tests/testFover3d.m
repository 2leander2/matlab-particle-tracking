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

    fprintf('testFover3d.m: Running fover3d\n');
    result = fover3d(imageRaw, features);

    % IDL part commented out: since the result of this method is never used
    % for data evaluation and simply for visual feedback, a 1:1 copy is
    % no needed (to my knowledge) which is why I will stop working on this
    % for now.

    resultIdl = idlCall( ...
        "fover3d($1, $2)", ...
        "idl", "../functions/idl/idlCall.pro", imageRaw, features ...
    );

    assert(isequal(result, resultIdl), 'testFover3d: Test failed');
    fprintf('testFover3d.m: Test passed\n');
end