function res = bpass3d(image, lnoise, lobject, varargin)
    % BPASS3D  Implements a real-space bandpass filter to suppress pixel
    %   noise and slow-scale image variations while retaining information
    %   of a characteristic size. Works with anisotropic 3D cube data.
    %
    %   RES = BPASS3D(IMAGE, LNOISE, LOBJECT) filters the input image or
    %   data cube IMAGE using the characteristic length scales LNOISE and
    %   LOBJECT. LNOISE is the characteristic length scale of noise to
    %   suppress (in pixels), and LOBJECT is the approximate size of
    %   objects to retain (in pixels).
    %
    %   RES = BPASS3D(IMAGE, LNOISE, LOBJECT, 'PARAM1', VAL1, 'PARAM2',
    %   VAL2, ...) specifies optional parameter name/value pairs for
    %       advanced filtering options. Parameters include: 'noclip' - Flag
    %       to disable clipping of negative values (default: false) 'nopad'
    %       - Flag to disable padding of the input image (default: false)
    %
    %   Examples: res = bpass3d(image, 1, 5); res = bpass3d(image, 1, 5,
    %       'noclip', true); res = bpass3d(image, 1, 5, 'nopad', true); res
    %       = bpass3d(image, [1, 2, 3], [5, 10, 15]); res = bpass3d(image,
    %       [1, 2, 3], [5, 10, 15], 'noclip', true, 'nopad', true);

    p = inputParser;
    addParameter(p, 'noclip', false);
    addParameter(p, 'nopad', false);
    parse(p, varargin{:});
    noclip = p.Results.noclip;
    nopad = p.Results.nopad;

    if (~isscalar(lnoise) && isscalar(lobject)) || (isscalar(lnoise) && ~isscalar(lobject))
        error('bpass3d: Both length parameters must be scalars or 3-vectors!');
    end

    % X-direction masks
    bb = single(lnoise(1));
    w = round(max(lobject(1), 2 * bb));
    N = 2 * w + 1;
    r = (single(0:N - 1)' - w) / (2 * bb);

    gx = exp(-r.^2);
    gx = gx / sum(gx);
    bx = ones(N, 1, 'single') * (-1 / N);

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
        r = (single(0:N - 1)' - w) / (2 * bb);

        gy = exp(-r.^2);
        gy = gy / sum(gy);
        gy = gy';
        by = ones(N, 1, 'single') * (-1 / N);
        by = by';

        % Z-direction masks
        bb = single(lnoise(3));
        w = round(max(lobject(3), 2 * bb));
        N = 2 * w + 1;
        r = (single(0:N - 1)' - w) / (2 * bb);

        gz = exp(-r.^2);
        gz = gz / sum(gz);
        gz = gz';
        bz = ones(N, 1, 'single') * (-1 / N);
        bz = bz';
    end

    [nx, ny, nf] = size(image);

    % Pad out the array with average values if not using 'nopad'
    if (N >= nf) && nopad
        warning('bpass3d: Data cube thinner than convolution kernel!');
        warning("bpass3d: Disabling 'nopad' keyword to compensate.");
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
            ave(i) = sum(image(:, :, i), 'all') / (nx * ny);
        end
        g = zeros(nx + 2 * padxw, ny + 2 * padyw, nf + 2 * padzw, 'single');
        g(:, :, 1:padzw) = ave(1);
        g(:, :, nf - padzw + 1:end) = ave(end);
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

    b = g;

    % X and Y convolution
    for i = padzw + 1:nf - padzw
        g(:, :, i) = idlLikeConv(g(:, :, i), gx);
        g(:, :, i) = idlLikeConv(g(:, :, i), gy);

        b(:, :, i) = idlLikeConv(b(:, :, i), bx);
        b(:, :, i) = idlLikeConv(b(:, :, i), by);
    end

    % Z convolution (perform across slices)
    for i = padxw + 1:nx - padxw
        g(i, :, :) = idlLikeConv(squeeze(g(i, :, :)), gz);
        b(i, :, :) = idlLikeConv(squeeze(b(i, :, :)), bz);
    end

    % Remove padding if added
    if ~nopad
        g = g(padxw + 1:nx - padxw, padyw + 1:ny - padyw, padzw + 1:nf - padzw);
        b = b(padxw + 1:nx - padxw, padyw + 1:ny - padyw, padzw + 1:nf - padzw);
    end

    g = g + b;

    % Apply clipping or not based on 'noclip' flag
    if noclip
        res = g / factor;
    else
        res = max(g / factor, 0);
    end
end

function convolved = idlLikeConv(image, kernel)
    [m, n] = size(image);
    convolved = convn(image, kernel, 'valid');
    padRows = floor((m - size(convolved, 1)) / 2);
    padCols = floor((n - size(convolved, 2)) / 2);

    convolved = padarray(convolved, [padRows, padCols], 0, 'both');
end
