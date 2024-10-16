function testReadVteyeTiffIdl()
    % ----------------------------------------------------------------------------
    % Checks if the IDL and MATLAB code produce the same results when reading a TIFF stack.
    % ----------------------------------------------------------------------------
    
    tiffStack = '../../data/test_tiff_stacks/cropped_test.tif';
    
    % Add the functions folder to the MATLAB path where the readVteyeTiff function is located
    addpath(genpath('../functions'));

    images = readVteyeTiff(tiffStack);
    imagesIdl = idlCall(sprintf('read_vteye_tiff(''%s'')', relToAbsPath(tiffStack)), "idl", "../functions/idlCall.pro");

    absDifference = abs(images(:,:,1) - imagesIdl(:,:,1));
    meanDifference = mean(absDifference(:));
    figure, surf(absDifference), shading 'interp';

    assert(meanDifference == 0, ...
           'Test failed. The output does not match the expected result within the specified tolerance. Mean difference: %f', ...
           meanDifference);

    fprintf('Test passed\n');
end