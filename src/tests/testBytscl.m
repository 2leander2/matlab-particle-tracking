function testBytscl()
    % TESTBYTSCL  Test the BYTSCL function.
    %
    %   TESTBYTSCL() Tests the BYTSCL function against the native
    %   implementation in IDL.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    imageRaw = single(readVteyeTiff(tiffStackRaw));
    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", "idl", "../functions/idl/idlCall.pro", imageRaw);

    assert(isequal(imageBytscl, imageBytsclIdl));
    disp("testBytscl.m: All tests passed.");
end