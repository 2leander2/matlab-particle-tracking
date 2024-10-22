function testReadVteyeTiff()
    % TESTREADVTEYETIFF  Tests the readVteyeTiff function
    %
    %   TESTREADVTEYETIFF() Tests the readVteyeTiff function with a test TIFF stack
    %   and checks if the dimensions are correct.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStack = '../../data/test_tiff_stacks/cropped_test.tif';
    
    image = readVteyeTiff(tiffStack);
    dimensions = size(image);
    
    % Check if the dimensions match the expected
    expectedDimensions = [512, 268, 144];
    assert(isequal(dimensions, expectedDimensions), ...
        'testReadVteyeTiff.m: Test failed. Expected dimensions: [512, 268, 144], Actual: [%d, %d, %d]', dimensions(1), dimensions(2), dimensions(3));
    fprintf('testReadVteyeTiff.m: Test passed\n');

end
