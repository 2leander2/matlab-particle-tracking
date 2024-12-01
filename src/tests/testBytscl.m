function testBytscl()
    % TESTBYTSCL  Test the BYTSCL function.
    %
    %   TESTBYTSCL() Tests the BYTSCL function against the native
    %   implementation in IDL.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    imageRaw = readVteyeTiff(tiffStackRaw);
    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", "idl", "../functions/idl/idlCall.pro", imageRaw);

    relTolerance = 0;
    epsilon = 0;

    desc = sprintf('tol=%.1f%%, eps=%.1e', relTolerance, epsilon);
    assert3dImagesEqual(imageBytscl, imageBytsclIdl, desc, relTolerance, epsilon, true);
end