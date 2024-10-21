function testWriteTiffStack()
    % ----------------------------------------------------------------------------
    % Writes a 3D image to a TIFF file for comparison with the MATLAB implementation.
    % ----------------------------------------------------------------------------
    
    tiffStackRead = '../../data/test_tiff_stacks/cropped_test.tif';
    tiffStackWrite = '../../data/test_tiff_stacks/write_test.tif';
    
    images = readVteyeTiff(tiffStackRead);
    writeTiffStack(images, tiffStackWrite);
    
    writtenImages = readVteyeTiff(tiffStackWrite);
    
    assert(isequal(writtenImages, images), 'The written image is not the same as the original image.');
    fprintf('Test passed.\n');
end