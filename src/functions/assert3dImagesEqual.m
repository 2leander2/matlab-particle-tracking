function assert3dImagesEqual(image1, image2, desc, relTolerance, epsilon, showFigure)
    percentageError = abs(image1 - image2) ./ (abs(image1) + epsilon) * 100;
    meanPercentageErrorPerSlice = squeeze(mean(mean(percentageError, 1), 2));
    [maxMeanPercentageError, maxSliceIdx] = max(meanPercentageErrorPerSlice);
    maxSlice = percentageError(:, :, maxSliceIdx);
    
    if showFigure
        figure();
        
        surf(maxSlice);
        shading 'interp';
        title(sprintf('Error distribution (Slice %d)\n%s', maxSliceIdx, desc));
        xlabel('X');
        ylabel('Y');
        zlabel('Error %');
        colorbar;
    end

    assert(maxMeanPercentageError <= relTolerance, 'Test failed. Mean percentage error: %f%%\n', maxMeanPercentageError);
    fprintf('Test passed\n');
end