function testReadVteyeTiff()
    % TESTREADVTEYETIFF  Tests the readVteyeTiff function
    %
    %   TESTREADVTEYETIFF() Tests the readVteyeTiff function with a test TIFF stack
    %   and checks if the dimensions are correct.

    tiffStack = '../../data/test_tiff_stacks/cropped_test.tif';
    
    % Add the functions folder to the MATLAB path where the readVteyeTiff function is located
    addpath(genpath('../functions'));

    images = readVteyeTiff(tiffStack);
    dimensions = size(images);
    
    % Check if the dimensions match the expected
    expectedDimensions = [512, 268, 144];
    assert(isequal(dimensions, expectedDimensions), ...
        'testReadVteyeTiff.m: Test failed. Expected dimensions: [512, 268, 144], Actual: [%d, %d, %d]', dimensions(1), dimensions(2), dimensions(3));
    fprintf('testReadVteyeTiff.m: Test passed\n');

end
