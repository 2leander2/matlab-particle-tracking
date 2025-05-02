function assert3dImagesEqual(image1, image2, desc, relTolerance, epsilon, showFigure)
    % ASSERT3DIMAGESEQUAL  Asserts that two 3D images are equal within a
    %   relative tolerance. It also displays the error distribution of the
    %   slice with the maximum mean percentage error.
    %
    %   ASSERT3DIMAGESEQUAL(IMAGE1, IMAGE2, DESC, RELTOLERANCE, EPSILON,
    %   SHOWFIGURE) asserts that the 3D images IMAGE1 and IMAGE2 are equal
    %   within a relative tolerance RELTOLERANCE. DESC is a description of
    %   the test. EPSILON is a small positive value to avoid division by
    %   zero. SHOWFIGURE is a boolean flag to display the error
    %   distribution.
    %
    %   IMAGE1 and IMAGE2 are 3D matrices (x, y, z) where each slice is a
    %   2D image.
    %
    %   Example: assert3dImagesEqual(image1, image2, 'Test description',
    %       1e-6, 1e-9, true);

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

    assert(maxMeanPercentageError <= relTolerance, ...
           'assert3dImagesEqual.m: Assert failed. Mean percentage error: %f%%\n', ...
           maxMeanPercentageError);
    fprintf('assert3dImagesEqual.m: Test passed\n');
end
