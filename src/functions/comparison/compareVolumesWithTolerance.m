function [equalWithinTol, maxNormalizedError, normalizedErrorVolume] = ...
    compareVolumesWithTolerance(actual, expected, tolerance, showFigure)
    if nargin < 4
        showFigure = false;
    end
    if ndims(actual) ~= 3 || ndims(expected) ~= 3
        error('compareVolumesWithTolerance.m: Inputs must be 3D volumes');
    end
    if ~isequal(size(actual), size(expected))
        error('compareVolumesWithTolerance.m: Inputs must have the same dimensions');
    end
    if tolerance < 0
        error('compareVolumesWithTolerance.m: Tolerance must be non-negative');
    end

    actual = double(actual);
    expected = double(expected);

    expectedRange = max(expected(:)) - min(expected(:));
    normalizedErrorVolume = abs(actual - expected) ./ expectedRange;

    maxNormalizedError = max(normalizedErrorVolume(:));
    equalWithinTol = all(normalizedErrorVolume(:) <= tolerance);

    if showFigure
        try
            fig = uifigure('Name', 'Normalized Error Visualization');
            gl = uigridlayout(fig, [1, 2]);
            gl.ColumnWidth = {'1x', 60};
            gl.RowHeight = {'1x'};
            gl.Padding = [10 10 10 10];

            uip = uipanel(gl);
            uip.Layout.Row = 1;
            uip.Layout.Column = 1;
            viewer = viewer3d(uip, 'BackgroundColor', [0 0 0], 'BackgroundGradient', 'off');

            % emphasize low to medium error values
            colormap = parula(256);
            alphamap = linspace(0, 1, 256);
            vol = volshow(normalizedErrorVolume, ...
                          'Parent', viewer, ...
                          'RenderingStyle', 'VolumeRendering', ...
                          'Colormap', colormap, ...
                          'Alphamap', alphamap);

            ax = axes(gl, 'Visible', 'off');
            ax.Layout.Row = 1;
            ax.Layout.Column = 2;
            ax.Colormap = vol.Colormap;
            ax.CLim = [0, max(normalizedErrorVolume(:)) * 100];
            cb = colorbar(ax);
            cb.Label.String = 'Normalized Error in %';

            fig.Color = viewer.BackgroundColor;
            uip.BackgroundColor = viewer.BackgroundColor;
        catch ME
            warning(ME.identifier, 'compareVolumesWithTolerance.m: %s', ME.message);
        end
    end
end
