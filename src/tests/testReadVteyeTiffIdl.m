function testReadVteyeTiffIdl()
    % TESTREADVTEYETIFFIDL  Tests the readVteyeTiff function against the IDL version.
    %
    %   TESTREADVTEYETIFFIDL() Tests the readVteyeTiff function with a test TIFF stack
    %   and checks if the IDL and MATLAB code produce the same results when reading a TIFF stack.
    
    tiffStack = '../../data/test_tiff_stacks/cropped_test.tif';
    
    addpath(genpath('../functions'));

    images = readVteyeTiff(tiffStack);
    imagesIdl = idlCall(sprintf('readVteyeTiff(''%s'')', relToAbsPath(tiffStack)), "idl", "../functions/idl/idlCall.pro");

    assert(isequal(images, imagesIdl), 'testReadVteyeTiffIdl.m: The read image is not the same as the idl written image.');
    fprintf('testReadVteyeTiffIdl.m: Test passed.\n');
end