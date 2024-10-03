function testReadVteyeTiff()
    % ----------------------------------------------------------------------------
    % NAME:
    %   testReadVteyeTiff
    %
    % PURPOSE:
    %   Checks the dimensions of the test TIFF stack. If it is not 512x512x144,
    %   it will print the faulty dimensions.
    % ----------------------------------------------------------------------------
    
    % Specify the path to the test TIFF file
    tiffStack = '../../data/raw_tiff_stacks/test.tif';
    
    % Add the functions folder to the MATLAB path where the readVteyeTiff function is located
    addpath(genpath('../functions'));

    % Read the TIFF stack using the previously defined function
    images = readVteyeTiff(tiffStack);
    
    % Get the dimensions of the image
    dimensions = size(images);
    
    % Print the dimensions for verification
    disp('Images dimensions:');
    disp(dimensions);
    
    % Check if the dimensions match the expected
    expectedDimensions = [512, 512, 144];
    if ~isequal(dimensions, expectedDimensions)
        fprintf('Test failed. Expected dimensions: [512, 512, 144], Actual: [%d, %d, %d]\n', dimensions);
    else
        fprintf('Test passed\n');
    end
end
