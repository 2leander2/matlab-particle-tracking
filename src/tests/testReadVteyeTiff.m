function testReadVteyeTiff()
    % TESTREADVTEYETIFFIDL  Tests the readVteyeTiff function against the IDL version.
    %
    %   TESTREADVTEYETIFFIDL() Tests the readVteyeTiff function with a test TIFF stack
    %   and checks if the IDL and MATLAB code produce the same results when reading a TIFF stack.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStack = '../../data/test_tiff_stacks/cropped_test.tif';

    image = readVteyeTiff(tiffStack);
    imageIdl = idlCall( ...
                       sprintf('readVteyeTiff(''%s'')', relToAbsPath(tiffStack)), ...
                       "idl", "../functions/idl/idlCall.pro", false);

    assert(isequal(image, imageIdl), ...
           'testReadVteyeTiffIdl.m: The read image is not the same as the idl written image.');
    fprintf('testReadVteyeTiffIdl.m: Test passed.\n');
end
