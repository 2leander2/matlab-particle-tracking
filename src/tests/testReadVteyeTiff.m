function testReadVteyeTiff()
    % ----------------------------------------------------------------------------
    % Checks the dimensions of the test TIFF stack. 
    % If it is not 512x512x144, it will print the faulty dimensions.
    % ----------------------------------------------------------------------------
    
    tiffStack = '../../data/test_tiff_stacks/read_test.tif';
    
    % Add the functions folder to the MATLAB path where the readVteyeTiff function is located
    addpath(genpath('../functions'));

    images = readVteyeTiff(tiffStack);
    dimensions = size(images);
    
    % Check if the dimensions match the expected
    expectedDimensions = [512, 512, 144];
    assert(isequal(dimensions, expectedDimensions), ...
        'Test failed. Expected dimensions: [512, 512, 144], Actual: [%d, %d, %d]', dimensions(1), dimensions(2), dimensions(3));
    fprintf('Test passed\n');

end
