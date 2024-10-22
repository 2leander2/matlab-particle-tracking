function testWriteTiffStack()
    % TESTWRITETIFFSTACK  Test the writeTiffStack function.
    %
    %   TESTWRITETIFFSTACK() Tests the writeTiffStack function with a test TIFF stack
    %   and checks if the written image is the same as the original image.
    
    tiffStackRead = '../../data/test_tiff_stacks/cropped_test.tif';
    tiffStackWrite = '../../data/test_tiff_stacks/write_test.tif';
    
    images = readVteyeTiff(tiffStackRead);
    writeTiffStack(images, tiffStackWrite);
    
    writtenImages = readVteyeTiff(tiffStackWrite);
    
    assert(isequal(writtenImages, images), 'testWriteTiffStack.m: The written image is not the same as the original image.');
    fprintf('testWriteTiffStack.m: Test passed.\n');
end