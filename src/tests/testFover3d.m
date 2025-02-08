function testFover3d()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    lobject = [1, 1, 1];
    lnoise = [15, 15, 9];
    diameter = [15, 15, 9];
    separation = [5, 5, 2];
    threshold = 0.5;

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBpassed = bpass3d(imageRaw, lobject, lnoise);

    features = feature3d(imageBpassed, diameter, 'separation', separation, 'threshold', threshold);
    result = fover3d(imageRaw, features);
    resultIdl = idlCall( ...
        "fover3d($1, $2)", ...
        "idl", "../functions/idl/idlCall.pro", imageRaw, features ...
    );

    assert(isequal(result, resultIdl), 'testFover3d: Test failed');
    fprintf('testFover3d.m: Test passed\n');
end