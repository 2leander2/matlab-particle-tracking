function testBpass3d()
    % ----------------------------------------------------------------------------
    % Checks if the bpass3d function returns the expected output.
    % The expected output is from the idlCall call.
    % ----------------------------------------------------------------------------

    dbstop if error;
    tiffStackRaw = '../../data/test_tiff_stacks/cropped_test.tif';

    addpath(genpath('../functions'));
    imagesRaw = readVteyeTiff(tiffStackRaw);

    fprintf("Testing with parameters 50, 15\n");
    testParameters(imagesRaw, 50, 15, 5, 5);

    fprintf("Testing with parameters [2, 2, 1], [15, 15, 9]\n");
    testParameters(imagesRaw, [2, 1, 1], [15, 15, 9], 2, 2);

    fprintf("Testing with parameters [1, 1, 1], [17, 17, 17]\n");
    testParameters(imagesRaw, [1, 1, 1], [17, 17, 17], 2, 2);

    fprintf("Testing with parameters [2, 2, 2], [70, 7, 1]\n");
    testParameters(imagesRaw, [2, 2, 2], [70, 7, 1], 2, 2);
end

function testParameters(imagesRaw, lnoise, lobject, relTolerance, epsilon)
    imagesBpassed = bpass3d(imagesRaw, lnoise, lobject);
    imagesBpassedIdlBridge = idlCall("bpass3d(%1, %2, %3)", "idl", "../functions/idlCall.pro", imagesRaw, lnoise, lobject);
    
    percentageError = abs(imagesBpassed - imagesBpassedIdlBridge) ./ (abs(imagesBpassed) + epsilon) * 100;
    meanPercentageErrorPerSlice = squeeze(mean(mean(percentageError, 1), 2));
    [maxMeanPercentageError, maxSliceIdx] = max(meanPercentageErrorPerSlice);
    maxSlice = percentageError(:, :, maxSliceIdx);
    
    lnoiseStr = mat2str(lnoise);
    lobjectStr = mat2str(lobject);
    
    figName = sprintf('bpass3d_ln%s_lo%s_tol%.1f_eps%.1e', lnoiseStr, lobjectStr, relTolerance, epsilon);
    figure('Name', figName, 'NumberTitle', 'off');
    
    surf(maxSlice);
    shading 'interp';
    title(sprintf('Error distribution (Slice %d)\nlnoise=%s, lobject=%s, tol=%.1f%%, eps=%.1e', ...
        maxSliceIdx, lnoiseStr, lobjectStr, relTolerance, epsilon));
    xlabel('X');
    ylabel('Y');
    zlabel('Error %');
    colorbar;
    
    assert(maxMeanPercentageError < relTolerance, 'Test failed. Mean percentage error: %f%%\n', maxMeanPercentageError);
    fprintf('Test passed\n');
end