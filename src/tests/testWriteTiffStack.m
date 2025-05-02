function testWriteTiffStack()
    % TESTWRITETIFFSTACKIDL  Tests if the IDL and MATLAB code produce the
    % same results when writing a TIFF stack.
    %
    %   TESTWRITETIFFSTACKIDL() Tests the writeTiffStack function with a test TIFF stack
    %   and checks if the IDL and MATLAB code produce the same results when writing a TIFF stack.

    tiffStackRead = '../../data/test_tiff_stacks/cropped_test.tif';
    tiffStackWrite = '../../data/test_tiff_stacks/cropped_write_test.tif';
    tiffStackWriteIdl = '../../data/test_tiff_stacks/cropped_write_test_idl.tif';

    addpath(genpath('../functions'));

    image = readVteyeTiff(tiffStackRead);

    writeTiffStack(image, tiffStackWrite);
    idlCall( ...
            sprintf("writeTiffStack, '%s', $1", relToAbsPath(tiffStackWriteIdl)), ...
            "idl", "../functions/idl/idlCall.pro", ...
            false, image);

    writtenImage = readVteyeTiff(tiffStackWrite);
    writtenImageIdl = readVteyeTiff(tiffStackWriteIdl);

    assert(isequal(writtenImage, writtenImageIdl), ...
           'testWriteTiffStackIdl.m: The written image is not the same as the idl written image.');
    fprintf('testWriteTiffStackIdl.m: Test passed.\n');
end
