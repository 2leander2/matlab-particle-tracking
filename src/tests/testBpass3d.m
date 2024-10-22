function testBpass3d()
    % ----------------------------------------------------------------------------
    % Checks if the bpass3d function returns the expected output.
    % The expected output is from the idlCall call.
    % ----------------------------------------------------------------------------

    dbstop if error;
    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    addpath(genpath('../functions'));
    imagesRaw = readVteyeTiff(tiffStackRaw);

    fprintf("Testing with parameters [2, 1, 1], [15, 15, 9]\n");
    testParameters(imagesRaw, [2, 1, 1], [15, 15, 9], 0.1, 2);

    fprintf("Testing with parameters [1, 1, 1], [17, 17, 17]\n");
    testParameters(imagesRaw, [1, 1, 1], [17, 17, 17], 0.1, 2);

    fprintf("Testing with parameters [2, 2, 2], [70, 7, 1]\n");
    testParameters(imagesRaw, [2, 2, 2], [70, 7, 1], 0.1, 2);

    fprintf("Testing with parameters 50, 15\n");
    testParameters(imagesRaw, 50, 15, 0.1, 5);

    fprintf("All tests passed\n");
end

function testParameters(imagesRaw, lnoise, lobject, relTolerance, epsilon)
    imagesBpassed = bpass3d(imagesRaw, lnoise, lobject);
    imagesBpassedIdlBridge = idlCall("bpass3d($1, $2, $3)", "idl", "../functions/idl/idlCall.pro", imagesRaw, lnoise, lobject);
    desc = sprintf('lnoise=%s, lobject=%s, tol=%.1f%%, eps=%.1e', ...
        mat2str(lnoise), mat2str(lobject), relTolerance, epsilon);
    
    assert3dImagesEqual(imagesBpassed, imagesBpassedIdlBridge, desc, relTolerance, epsilon, true);
end