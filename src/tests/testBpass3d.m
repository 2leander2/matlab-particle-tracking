function testBpass3d()
    % ----------------------------------------------------------------------------
    % Checks if the bpass3d function returns the expected output.
    % The expected output is from the idlCall call.
    % ----------------------------------------------------------------------------

    dbstop if error;
    tiffStackRaw = '../../data/test_tiff_stacks/write_test.tif';

    lnoise = [1, 1, 1];
    lobject = [15, 15, 9];
    tolerance = 1e-2;

    addpath(genpath('../functions'));

    imagesRaw = readVteyeTiff(tiffStackRaw);
    imagesBpassed = uint16(bpass3d(imagesRaw, lnoise, lobject));
    imagesBpassedIdlBridge = uint16(idlCall("bpass3d(%1, %2, %3)", "idl", "../functions/idlCall.pro", imagesRaw, lnoise, lobject));
    % imagesBpassedIdlBridge = readVteyeTiff('../../data/test_tiff_stacks_idl/write_test_bpass.tif');

    absDifference = abs(imagesBpassed(:,:,1) - imagesBpassedIdlBridge(:,:,1));
    meanDifference = mean(absDifference(:));
    figure, surf(absDifference), shading 'interp';
    
    assert(meanDifference < tolerance, 'Test failed. The output does not match the expected result within the specified tolerance. Mean difference: %f\n', ...
        meanDifference);
    fprintf('Test passed\n');
end