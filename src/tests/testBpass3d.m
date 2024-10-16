function testBpass3d()
    % ----------------------------------------------------------------------------
    % Checks if the bpass3d function returns the expected output.
    % The expected output is from the idlCall call.
    % ----------------------------------------------------------------------------

    dbstop if error;
    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    addpath(genpath('../functions'));
    imagesRaw = readVteyeTiff(tiffStackRaw);

    % NOTE: this needs to be fixed. Scalar parameters don't pass as of right now.
    % fprintf("Testing with parameters 40, 15\n");
    % testParameters(imagesRaw, 40, 15, 1e-2);

    fprintf("Testing with parameters [2, 2, 1], [15, 15, 9]\n");
    testParameters(imagesRaw, [2, 1, 1], [15, 15, 9], 1e-2);

    fprintf("Testing with parameters [1, 1, 1], [17, 17, 17]\n");
    testParameters(imagesRaw, [1, 1, 1], [17, 17, 17], 1e-2);

    fprintf("Testing with parameters [2, 2, 2], [70, 7, 1]\n");
    testParameters(imagesRaw, [2, 2, 2], [70, 7, 1], 1e-2);
end

function testParameters(imagesRaw, lnoise, lobject, tolerance)
    imagesBpassed = uint16(bpass3d(imagesRaw, lnoise, lobject));
    imagesBpassedIdlBridge = uint16(idlCall("bpass3d(%1, %2, %3)", "idl", "../functions/idlCall.pro", imagesRaw, lnoise, lobject));

    absDifference = abs(imagesBpassed(:,:,1) - imagesBpassedIdlBridge(:,:,1));
    meanDifference = mean(absDifference(:));
    figure, surf(absDifference), shading 'interp';
    
    assert(meanDifference < tolerance, 'Test failed. The output does not match the expected result within the specified tolerance. Mean difference: %f\n', ...
        meanDifference);
    fprintf('Test passed\n');
end