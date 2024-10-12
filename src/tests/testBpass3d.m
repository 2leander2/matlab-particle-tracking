function testBpass3d()
    % ----------------------------------------------------------------------------
    % Checks if the bpass3d function returns the expected output.
    % The expected output is from the idlCall call.
    % The test is performed on the first 2 slices only, because as of right now the idlCall implementation is rather slow.
    % ----------------------------------------------------------------------------

    dbstop if error;
    tiffStackRaw = '../../data/test_tiff_stacks/write_test.tif';

    lnoise = [1, 1, 1];
    lobject = [7.5, 7.5, 7.5];
    tolerance = 1e-2;

    addpath(genpath('../functions'));

    imagesRaw = readVteyeTiff(tiffStackRaw);
    imagesRaw = single(imagesRaw);
    imagesBpassedIdlBridge = idlCall("bpass3d(%1, %2, %3)", "idl", "../functions/idlCall.pro", imagesRaw, lnoise, lobject);
    imagesBpassed = bpass3d(imagesRaw, lnoise, lobject);

    absDifference = abs(imagesBpassed(:,:,1) - imagesBpassedIdlBridge(:,:,1));
    meanDifference = mean(absDifference(:));
    figure, surf(absDifference), shading 'interp';
    
    assert(meanDifference < tolerance, 'Test failed. The output does not match the expected result within the specified tolerance. Mean difference: %f\n', ...
        meanDifference);
    fprintf('Test passed\n');
end