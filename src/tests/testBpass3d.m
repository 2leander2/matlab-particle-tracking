function testBpass3d()
    %  TESTBPASS3D  Test the bpass3d function
    %
    %   TESTBPASS3D() Tests the bpass3d function with different parameters 
    %   and compares the results with the IDL implementation.

    dbstop if error;
    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    addpath(genpath('../functions'));
    imagesRaw = readVteyeTiff(tiffStackRaw);

    fprintf("testBpass3d.m: Testing with parameters [2, 1, 1], [15, 15, 9]\n");
    testParameters(imagesRaw, [2, 1, 1], [15, 15, 9], 0.1, 2);

    fprintf("testBpass3d.m: Testing with parameters [1, 1, 1], [17, 17, 17]\n");
    testParameters(imagesRaw, [1, 1, 1], [17, 17, 17], 0.1, 2);

    fprintf("testBpass3d.m: Testing with parameters [2, 2, 2], [70, 7, 1]\n");
    testParameters(imagesRaw, [2, 2, 2], [70, 7, 1], 0.1, 2);

    fprintf("testBpass3d.m: Testing with parameters 50, 15\n");
    testParameters(imagesRaw, 50, 15, 0.1, 5);

    fprintf("testBpass3d.m: All tests passed\n");
end

function testParameters(imagesRaw, lnoise, lobject, relTolerance, epsilon)
    imagesBpassed = bpass3d(imagesRaw, lnoise, lobject);
    imagesBpassedIdlBridge = idlCall("bpass3d($1, $2, $3)", "idl", "../functions/idl/idlCall.pro", imagesRaw, lnoise, lobject);
    desc = sprintf('lnoise=%s, lobject=%s, tol=%.1f%%, eps=%.1e', ...
        mat2str(lnoise), mat2str(lobject), relTolerance, epsilon);
    
    assert3dImagesEqual(imagesBpassed, imagesBpassedIdlBridge, desc, relTolerance, epsilon, true);
end