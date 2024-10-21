function testWriteTiffStackIdl()
    % ----------------------------------------------------------------------------
    % Checks if the IDL and MATLAB code produce the same results when writing a TIFF stack.
    % ----------------------------------------------------------------------------
    
    tiffStackRead = '../../data/test_tiff_stacks/cropped_test.tif';
    tiffStackWrite = '../../data/test_tiff_stacks/cropped_write_test.tif';
    tiffStackWriteIdl = '../../data/test_tiff_stacks/cropped_write_test_idl.tif';
    
    addpath(genpath('../functions'));

    images = readVteyeTiff(tiffStackRead);
    
    writeTiffStack(images, tiffStackWrite);
    idlCall(sprintf("write_tiff_stack, '%s', $1", relToAbsPath(tiffStackWriteIdl)), "idl", "../functions/idl/idlCall.pro", images);

    writtenImages = readVteyeTiff(tiffStackWrite);
    writtenImagesIdl = readVteyeTiff(tiffStackWriteIdl);
    
    assert(isequal(writtenImages, writtenImagesIdl), 'The written image is not the same as the idl written image.');
    fprintf('Test passed.\n');
end