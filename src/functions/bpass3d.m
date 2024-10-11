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
    r = (0:N-1) - w;
    r = r / (2 * bb);

    gx = exp(-r.^2);
    gx = gx / sum(gx);  % Normalize Gaussian kernel
    bx = -ones(N, 1, 'single') / N;  % Boxcar filter (uniform subtraction)

    % Compute scaling factor for output normalization
    factor = (sum(gx.^2) - 1 / N);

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
        r = (0:N-1) - w;
        r = r / (2 * bb);

        gy = exp(-r.^2);
        gy = gy / sum(gy);  % Normalize Gaussian kernel for Y
        gy = gy';
        by = -ones(N, 1, 'single') / N;
        by = by';

        % Z-direction masks
        bb = single(lnoise(3));
        w = round(max(lobject(3), 2 * bb));
        N = 2 * w + 1;
        r = (0:N-1) - w;
        r = r / (2 * bb);

        gz = exp(-r.^2);
        gz = gz / sum(gz);  % Normalize Gaussian kernel for Z
        gz = gz';
        bz = -ones(N, 1, 'single') / N;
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
        
        ave = zeros(nf, 1, 'single');
        for i = 1:nf
            ave(i) = sum(image(:, :, i), 'all', 'double') / (nx * ny);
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

    % X and Y convolutions
    for i = padzw + 1:nf - padzw
        g(:, :, i) = padConvn(g(:, :, i), gx);
        g(:, :, i) = padConvn(g(:, :, i), gy);

        b(:, :, i) = padConvn(b(:, :, i), bx);
        b(:, :, i) = padConvn(b(:, :, i), by);
    end

    % Z convolution (perform across slices)
    % fprintf('%.16f\n', sum(squeeze(g(1, :, :)), 'all', 'double'));
    for i = padxw + 1:nx - padxw
        g(i, :, :) = idlLikeConvol(squeeze(g(i, :, :)), gz);
        b(i, :, :) = idlLikeConvol(squeeze(b(i, :, :)), bz);
    end

    fprintf('%.16f\n', sum(g, 'all', 'double'));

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

function padded = padConvn(image, kernel)
    % ----------------------------------------------------------------------------
    % 'Valid' convolution with padding, imitating the behavior of the 'convol' function in IDL.
    % Inputs:
    %   image  - 2D array representing the input image
    %   kernel - 2D array representing the convolution kernel
    % Outputs:
    %   padded - 2D array representing the padded image
    % ----------------------------------------------------------------------------
    
    % Get the size of the image and kernel
    [m, n] = size(image);
    
    % Convolve the image with the kernel
    convolved = convn(image, kernel, 'valid');

    % Pad the image with zeros
    padded = padarray(convolved, [floor((m-size(convolved,1))/2), floor((n-size(convolved,2))/2)], 0, 'both');
end

function result = idlLikeConvol(image, kernel)
    [m, n] = size(image);
    [km, kn] = size(kernel);
    
    % Ensure kernel is odd-sized
    if mod(km, 2) == 0 || mod(kn, 2) == 0
        error('Kernel dimensions must be odd');
    end
    
    % Pad the image
    padded = padarray(image, [(km-1)/2, (kn-1)/2]);
    
    % Flip the kernel for correlation (equivalent to convolution with flipped kernel)
    kernel = rot90(kernel, 2);
    
    % Perform convolution using conv2 (faster than nested loops)
    result = conv2(padded, kernel, 'valid');
    
    % Handle edge effects
    result(:, 1) = 0;
    result(:, end) = 0;
end