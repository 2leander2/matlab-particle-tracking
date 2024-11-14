function features = feature3d(image, diameter, separation, masscut, threshold)
    if nargin < 5
        threshold = 0; % "Null" value
        if nargin < 4
            masscut = 0;
            if nargin < 3
                separation = diameter - 1;
            end
        end
    elseif threshold <= 0 || threshold >= 0.9
        error('feature3d.m: Threshold must be between 0 and 0.9!');
    end

    if isscalar(diameter)
        diameter = single([diameter, diameter, diameter]);
    end
    extent = uint16(diameter) + 1;
    extent = extent + mod((extent + 1), 2);

    sz = size(image);
    nx = sz(1);
    ny = sz(2);
    nz = sz(3);

    separation = single(separation);
    if isscalar(separation)
        separation = single([separation, separation, separation]);
    end

    a = zeros(nx + extent(1), ny + extent(2), nz + extent(3), 'single');
    extentHalf = idivide(extent, 2);
    for i = 1:nz
        a( ...
            extentHalf(1) + 1 : extentHalf(1) + nx, ...
            extentHalf(2) + 1 : extentHalf(2) + ny, ...
            extentHalf(3) + i) ...
        = image(:, :, i);
    end

    nx = nx + extent;
    ny = ny + extent;

    loc = llmx3d(a, separation, extentHalf);
    features = loc;
    return;
end

function localMax = llmx3d(image, sep, pad)
    pad = double(pad);
    a = image;
    allmin = min(a(:));

    a(1, 1) = allmin;
    a = int16(bytscl(a, single(255)));
    allmin = a(1, 1);

    nx = numel(a(:, 1, 1));
    ny = numel(a(1, :, 1));
    nz = numel(a(1, 1, :));
    bignum = nx * ny * nz;

    extent = int16(sep .* 2) + 1;
    extent = extent + mod((extent + 1), 2);
    rsq = lrsqd3d(extent, sep(2) / sep(1), sep(3) / sep(1));
    mask = rsq < (sep(1)) .^ 2;

    bmask = zeros(nx, ny, extent(3), "uint8");
    bmask(1: extent(1), 1: extent(2), :) = mask;
    extentHalf = double(idivide(extent, 2));
    imask = bignum - nx * ny * extentHalf(3) ...
            - nx * extentHalf(2) - extentHalf(1);
    imask = find(bmask > 0) + imask;

    percentile = 0.7;

    hash = ones(nx, ny, nz, "uint8");
    % NOTE: due to bytscl being slightly different (NO IDEA WHY) ww differs
    % slightly.
    ww = find(a(:, :, pad(3) + 1 : nz - pad(3)) > allmin) + (nx * ny * pad(3));
    nww = numel(ww);
    ss = sort(a(ww));
    s = ww(ss(percentile * nww : end));
    ww = 0;
    s = [flip(s); 0];
    ns = numel(s);

    idx = 1;
    rr = s(idx);
    m = a(rr);
    r = -1;
    i = -1;
    erwidx = numel(s) - 1;
    
    while true
        % Get the actual local max in a small mask
        actmax = max(a(mod(rr + imask, bignum) + 1));  % +1 for MATLAB 1-based indexing
        
        % If our friend is a local max, then reset the big mask, update `r`
        if m >= actmax
            r = [r; rr];  % Append rr to r as a new row
            hash(mod(rr + imask, bignum) + 1) = 0;  % Set elements in the big mask to 0
        else
            % Find indices in the mask where elements are less than `m`
            mask_idx = mod(rr + imask, bignum) + 1;
            w = find(a(mask_idx) < m);  % MATLAB's `find` function
            if ~isempty(w)
                hash(mask_idx(w)) = 0;
            end
        end
        
        % Get the next non-nuked id
        while true
            idx = idx + 1;
            if idx > erwidx || hash(s(idx)) == 1
                break;
            end
        end
        
        % If idx is within limits, update `rr` and `m`; otherwise, set `m` to `allmin`
        if idx <= erwidx
            rr = s(idx);
            m = a(s(idx));
        else
            m = allmin;
        end
        
        % Exit condition for the outer loop
        if m <= allmin
            break;
        end
    end
    localMax = s;
end

function scaledImage = bytscl(image, top)
    if nargin < 2
        top = 255;
    end

    minimum = min(image(:));
    maximum = max(image(:));

    if (isfloat(image))
        scaledImage = (top + 0.9999) .* (image - minimum) ./ (maximum - minimum);
    else
        scaledImage = (top + 1) .* (image - minimum - 1) ./ (maximum - minimum);
    end

    scaledImage = uint8(scaledImage);
end

function r2 = lrsqd3d(extent, yRatio, zRatio)
    if nargin < 3
        zRatio = 1;
        if nargin < 2
            yRatio = 1;
        end
    end

    if (isscalar(extent))
        extent = zeros(3, 1, "int16") + extent;
    end

    x = extent(1);
    y = extent(2);
    z = extent(3);

    r2 = zeros(x, y, z, "single");
    xc = single(x - 1) / 2;
    yc = single(y - 1) / 2;
    zc = single(z - 1) / 2;

    yi = ones(y, 1, "single");
    xi = ones(y, 1, "single");

    xa = (single(0:x - 1)' - xc);
    xa = xa.^2;
    ya = (single(0:y - 1)' - yc) ./ yRatio;
    ya = ya.^2;
    za = (single(0:z - 1)' - zc) ./ zRatio;
    za = za.^2;

    for i = 1:z
        r2(:, :, i) = (xa * xi') + (yi * ya') + za(i);
    end
end