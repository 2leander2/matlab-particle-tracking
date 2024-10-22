function testBpass3dIdl()
    % TESTBPASS3DIDL  Test bpass3d function against IDL implementation
    %
    %   TESTBPASS3DIDL() Tests the bpass3d function with different parameters
    %   and compares the results with the IDL implementation.

    dbstop if error;
    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    addpath(genpath('../functions'));
    imagesRaw = readVteyeTiff(tiffStackRaw);

    fprintf("testBpass3dIdl.m: Testing with parameters [2, 1, 1], [15, 15, 9]\n");
    testParameters(imagesRaw, '../../data/test_tiff_stacks_idl/bpass3d_[2,1,1]_[15,15,9].tif', [2, 1, 1], [15, 15, 9], 0, 0);

    fprintf("testBpass3dIdl.m: Testing with parameters [1, 1, 1], [17, 17, 17]\n");
    testParameters(imagesRaw, '../../data/test_tiff_stacks_idl/bpass3d_[1,1,1]_[17,17,17].tif', [1, 1, 1], [17, 17, 17], 0, 2);

    fprintf("testBpass3dIdl.m: Testing with parameters [2, 2, 2], [70, 7, 1]\n");
    testParameters(imagesRaw, '../../data/test_tiff_stacks_idl/bpass3d_[2,2,2]_[70,7,1].tif', [2, 2, 2], [70, 7, 1], 0, 2);

    fprintf("testBpass3dIdl.m: Testing with parameters 50, 15\n");
    testParameters(imagesRaw, '../../data/test_tiff_stacks_idl/bpass3d_50_15.tif', 50, 15, 0, 5);

    fprintf("testBpass3dIdl.m: All tests passed\n");
end

function testParameters(imagesRaw, tiffStackBpassedIdl, lnoise, lobject, relTolerance, epsilon)
    imagesBpassedIdlBridge = uint16(idlCall("bpass3d($1, $2, $3)", "idl", "../functions/idl/idlCall.pro", imagesRaw, lnoise, lobject));
    imagesBpassedIdl = readVteyeTiff(tiffStackBpassedIdl);
    desc = sprintf('lnoise=%s, lobject=%s, tol=%.1f%%, eps=%.1e', ...
        mat2str(lnoise), mat2str(lobject), relTolerance, epsilon);

    assert3dImagesEqual(imagesBpassedIdl, imagesBpassedIdlBridge, desc, relTolerance, epsilon, true);
end