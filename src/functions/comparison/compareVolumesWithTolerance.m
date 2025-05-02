function [equalWithinTol, maxHybridError, hybridErrorVolume] = ...
    compareVolumesWithTolerance(actual, expected, tolerance, showFigure)
    % COMPAREVOLUMESWITHTOLERANCE Compare two 3D volumes using hybrid tolerance.
    %
    %   [EQUALWITHTOL, MAXHYBRIDERR, HYBRIDERRORVOLUME] =
    %   compareVolumesWithTolerance(V1, V2, TOL, SHOWFIGURE) compares two
    %   3D arrays V1 and V2 using a hybrid absolute-relative error model:
    %
    %   - EQUALWITHTOL: true if all elements match within the given tolerance
    %   - MAXHYBRIDERR: maximum hybrid error encountered
    %   - HYBRIDERRORVOLUME: full 3D array of hybrid errors
    %
    %   Inputs:
    %       actual, expected - 3D numeric arrays (e.g., image stacks)
    %       tolerance        - Non-negative error tolerance
    %       showFigure       - Boolean flag to optionally show hybrid error volume using volshow
    %
    %   Example:
    %       [equal, maxErr, errVol] = compareVolumesWithTolerance(vol1, vol2, 1e-4, true);

    if nargin < 4
        showFigure = false;
    end
    if ~isequal(size(actual), size(expected))
        error('compareVolumesWithTolerance.m: Inputs must have the same dimensions');
    end
    if tolerance < 0
        error('compareVolumesWithTolerance.m: Tolerance must be non-negative');
    end

    % Calculate error volumes
    absErrorVolume = abs(actual - expected);
    relErrorVolume = absErrorVolume ./ (abs(expected) + eps);

    % Determine absolute threshold based on range of expected
    rangeExpected = max(expected(:)) - min(expected(:));
    absThreshold = 1e-3 * rangeExpected;

    % Use hybrid approach: absolute error for small values, relative otherwise
    useAbsolute = abs(expected) < absThreshold;
    hybridErrorVolume = zeros(size(expected));
    hybridErrorVolume(useAbsolute) = absErrorVolume(useAbsolute);
    hybridErrorVolume(~useAbsolute) = relErrorVolume(~useAbsolute);

    % Output results
    maxHybridError = max(hybridErrorVolume(:));
    equalWithinTol = all(hybridErrorVolume(:) <= tolerance);

    % Optional figure
    if showFigure
        try
            % Create figure with grid layout
            fig = uifigure('Name', 'Hybrid Error Visualization with Colorbar');
            gl = uigridlayout(fig, [1, 2]);
            gl.ColumnWidth = {'1x', 60}; % Left: flexible, Right: fixed for colorbar
            gl.RowHeight = {'1x'};
            gl.Padding = [10 10 10 10]; % Optional padding around edges

            % Panel and 3D viewer
            uip = uipanel(gl);
            uip.Layout.Row = 1;
            uip.Layout.Column = 1;
            viewer = viewer3d(uip, 'BackgroundColor', [0 0 0]);

            % Visualized volume
            visualVolume = hybridErrorVolume.^0.3;
            vol = volshow(visualVolume, ...
                          'Parent', viewer, ...
                          'RenderingStyle', 'VolumeRendering', ...
                          'Colormap', hot(256), ...
                          'Alphamap', linspace(0, 1, 256));

            % Axes for colorbar in second grid column
            ax = axes(gl, 'Visible', 'off');
            ax.Layout.Row = 1;
            ax.Layout.Column = 2;
            ax.Colormap = vol.Colormap;
            ax.CLim = [0, max(hybridErrorVolume(:)) * 100];
            cb = colorbar(ax);
            cb.Label.String = 'Hybrid Error in %';

            % Set figure background to match viewer
            fig.Color = viewer.BackgroundColor;
            uip.BackgroundColor = viewer.BackgroundColor;

        catch ME
            warning(ME.identifier, 'compareVolumesWithTolerance.m: %s', ME.message);
        end
    end
end
