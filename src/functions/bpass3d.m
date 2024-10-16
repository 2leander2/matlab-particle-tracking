function res = bpass3d(image, lnoise, lobject, varargin)
    % ----------------------------------------------------------------------------
    % Implements a real-space bandpass filter to suppress pixel noise and
    % slow-scale image variations while retaining information of a 
    % characteristic size. Works with anisotropic 3D cube data.
    % Inputs:
    %   image   - 3D array representing the input image or data cube
    %   lnoise  - Characteristic length scale of noise to suppress (in pixels)
    %   lobject - Approximate size of objects to retain (in pixels)
    %   varargin - Optional parameters for advanced filtering options (e.g. 
    %              boundary conditions, additional filter settings, etc.)
    % Outputs:
    %   res     - 3D array representing the bandpass filtered image or data cube
    % ----------------------------------------------------------------------------
    
    % Parse optional keywords
    p = inputParser;
    addParameter(p, 'noclip', false);
    addParameter(p, 'nopad', false);
    parse(p, varargin{:});
    noclip = p.Results.noclip;
    nopad = p.Results.nopad;

    % Check if lnoise and lobject are scalars or vectors
    if (~isscalar(lnoise) && isscalar(lobject)) || (isscalar(lnoise) && ~isscalar(lobject))
        error('Both length parameters must be scalars or 3-vectors!');
    end

    % X-direction masks
    bb = single(lnoise(1));
    w = round(max(lobject(1), 2 * bb));
    N = 2 * w + 1;
    r = (single(0:N - 1) - w) / (2 * bb);

    gx = exp(-r.^2);
    gx = gx / sum(gx);
    bx = ones(1, N, 'single') * (-1 / N);
    
    factor = sum(gx.^2) - 1 / N;

    % Handle Y- and Z-direction filters, similar to X
    if isscalar(lnoise)
        gy = gx';
        gz = gx';
        by = bx';
        bz = bx';
    else
        % Y-direction masks
        bb = single(lnoise(2));
        w = round(max(lobject(2), 2 * bb));
        N = 2 * w + 1;
        r = (single(0:N - 1) - w) / (2 * bb);

        gy = exp(-r.^2);
        gy = gy / sum(gy);  % Normalize Gaussian kernel for Y
        gy = gy';
        by = ones(1, N, 'single') * (-1 / N);
        by = by';

        % Z-direction masks
        bb = single(lnoise(3));
        w = round(max(lobject(3), 2 * bb));
        N = 2 * w + 1;
        r = (single(0:N - 1) - w) / (2 * bb);

        gz = exp(-r.^2);
        gz = gz / sum(gz);  % Normalize Gaussian kernel for Z
        gz = gz';
        bz = ones(1, N, 'single') * (-1 / N);
        bz = bz';
    end

    % Get image size
    [nx, ny, nf] = size(image);

    % Pad out the array with average values if not using 'nopad'
    if (N >= nf) && nopad
        warning('Data cube thinner than convolution kernel!');
        warning("Disabling 'nopad' keyword to compensate.");
        nopad = false;
    end

    if ~nopad
        % Padding amounts for each axis (identical behavior to IDL code)
        if isscalar(lobject)
            padxw = round(max(lobject(1), 2 * bb));
            padyw = round(max(lobject(1), 2 * bb));
            padzw = round(max(lobject(1), 2 * bb));
        else
            padxw = round(max(lobject(1), 2 * bb));
            padyw = round(max(lobject(2), 2 * bb));
            padzw = round(max(lobject(3), 2 * bb));
        end
        
        ave = zeros(1, nf, 'single');
        for i = 1:nf
            ave(i) = sum(image(:, :, i), 'all') / (nx * ny);
        end
        g = zeros(nx + 2 * padxw, ny + 2 * padyw, nf + 2 * padzw, 'single');
        g(:, :, 1:padzw) = ave(1);
        g(:, :, nf + padzw + 1:end) = ave(end);
        for i = 1:nf
            g(:, :, padzw + i) = ave(i);
        end
        g(padxw + 1:padxw + nx, padyw + 1:padyw + ny, padzw + 1:padzw + nf) = single(image);

        % Update dimensions to account for padding
        nx = nx + 2 * padxw;
        ny = ny + 2 * padyw;
        nf = nf + 2 * padzw;
    else
        g = single(image);
        padxw = 0;
        padyw = 0;
        padzw = 0;
    end

    b = g;  % Store original padded data for subtraction pass

    % NOTE: To match IDL convolution, the gx, gy, etc. need to be transposed. 
    % I don't know why, but it's the best match I could produce.
    % X and Y convolutions
    for i = padzw + 1:nf - padzw
        g(:, :, i) = idlLikeConv(g(:, :, i), gx');
        g(:, :, i) = idlLikeConv(g(:, :, i), gy');

        b(:, :, i) = idlLikeConv(b(:, :, i), bx');
        b(:, :, i) = idlLikeConv(b(:, :, i), by');
    end

    % Z convolution (perform across slices)
    for i = padxw + 1:nx - padxw
        g(i, :, :) = idlLikeConv(squeeze(g(i, :, :)), gz');
        b(i, :, :) = idlLikeConv(squeeze(b(i, :, :)), bz');
    end

    % Remove padding if added
    if ~nopad
        g = g(padxw + 1:nx - padxw, padyw + 1:ny - padyw, padzw + 1:nf - padzw);
        b = b(padxw + 1:nx - padxw, padyw + 1:ny - padyw, padzw + 1:nf - padzw);
    end

    % Combine original and subtracted (bandpass) components
    g = g + b;

    % Apply clipping or not based on 'noclip' flag
    if noclip
        res = g / factor;
    else
        res = max(g / factor, 0);  % Thresholding to avoid negative values
    end
end

function convolved = idlLikeConv(image, kernel)
    [m, n] = size(image);
    convolved = convn(image, kernel, 'valid');
    % Pad the image with zeros
    convolved = padarray(convolved, [floor((m-size(convolved,1))/2), floor((n-size(convolved,2))/2)], 0, 'both');
end