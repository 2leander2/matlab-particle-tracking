function testWriteTiffStack()
    % TESTWRITETIFFSTACKIDL  Tests if the IDL and MATLAB code produce the
    % same results when writing a TIFF stack.
    %
    %   TESTWRITETIFFSTACKIDL() Tests the writeTiffStack function with a test TIFF stack
    %   and checks if the IDL and MATLAB code produce the same results when writing a TIFF stack.

    tiffStackRead = '../../data/debug/images/timeseries_fewsteps/timeseries_fewsteps_t0001.tif';
    tiffStackWrite = '../../data/debug/images/temp_write_test.tif';
    tiffStackWriteIdl = '../../data/debug/images/temp_write_test_idl.tif';

    addpath(genpath('../functions'));

    image = readVteyeTiff(tiffStackRead);

    writeTiffStack(image, tiffStackWrite);
    idlCall(sprintf("write_tiff_stack, '%s', $1", relToAbsPath(tiffStackWriteIdl)), false, false, image);

    writtenImage = readVteyeTiff(tiffStackWrite);
    writtenImageIdl = readVteyeTiff(tiffStackWriteIdl);

    delete(tiffStackWrite);
    delete(tiffStackWriteIdl);

    assert(isequal(writtenImage, writtenImageIdl), ...
           'testWriteTiffStack.m: The written image is not the same as the idl written image.');
    disp('testWriteTiffStack.m: Test passed.');
end
