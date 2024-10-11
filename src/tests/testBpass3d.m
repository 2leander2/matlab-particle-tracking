function testBpass3d()
    % ----------------------------------------------------------------------------
    % Checks if the bpass3d function returns the expected output.
    % The expected output is from the IDL implementation of the function.
    % ----------------------------------------------------------------------------

    tiffStackRaw = '../../data/test_tiff_stacks/write_test.tif';
    tiffStackBpassed = '../../data/test_tiff_stacks_idl/write_test_bpass.tif';

    lnoise = [1, 1, 1];
    lobject = [7.5, 7.5, 7.5];
    tolerance = 100; % Tolerance for comparison

    % Add the functions folder to the MATLAB path where the bpass3d function is located
    addpath(genpath('../functions'));
    addpath("C:\Program Files\MATLAB\R2024a\toolbox\bfmatlab");

    imagesRaw = readVteyeTiff(tiffStackRaw);
    imagesBpassedIdl = readVteyeTiff(tiffStackBpassed);

    % Apply the bpass3d filter
    imagesBpassed = uint16(bpass3d(imagesRaw, lnoise, lobject));

    figure, imshow(imagesBpassed(:,:,1), []);
    figure, imshow(imagesBpassedIdl(:,:,1),[]);

    % Calculate the maximum absolute difference
    absDifference = abs(imagesBpassed(:,:,1) - imagesBpassedIdl(:,:,1));
    maxDifference = max(absDifference);
    figure, surf(absDifference), shading 'interp', shading;
    
    % Find the linear index of the maximum difference
    maxDiffIndexLinear = find(absDifference == maxDifference);

    % Get the size of the 3D images
    [i, j, k] = size(imagesBpassed);

    % Convert the linear index to subscript indices
    [maxDiffIndexX, maxDiffIndexY, maxDiffIndexZ] = ind2sub([i, j, k], maxDiffIndexLinear);

    % Check if the array matches the expected
    assert(maxDifference < tolerance, ...
           'Test failed. The output does not match the expected result within the specified tolerance. Maximum difference: %f at index: (%d, %d, %d)', ...
           maxDifference, maxDiffIndexX, maxDiffIndexY, maxDiffIndexZ);

    fprintf('Test passed\n');
end