function testWriteTiffStack()
    % ----------------------------------------------------------------------------
    % Writes a 3D image to a TIFF file for comparison with the MATLAB implementation.
    % ----------------------------------------------------------------------------
    
    tiffStackRead = '../../data/test_tiff_stacks/read_test.tif';
    tiffStackWrite = '../../data/test_tiff_stacks/write_test.tif';
    
    % Read the original image stack
    images = readVteyeTiff(tiffStackRead);
    
    % Write the test image stack to a TIFF file
    writeTiffStack(images, tiffStackWrite);
    
    % Read the written TIFF file
    writtenImages = readVteyeTiff(tiffStackWrite);
    
    % Compare the original and written images
    assert(isequal(writtenImages, images), 'The written image is not the same as the original image.');
    fprintf('Test passed.\n');
end