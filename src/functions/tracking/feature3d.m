function features = feature3d(image, diameter, varargin)
    p = inputParser;
    addParameter(p, 'separation', diameter - 1);
    addParameter(p, 'masscut', 0);
    addParameter(p, 'threshold', 0);
    parse(p, varargin{:});
    separation = p.Results.separation;
    masscut = p.Results.masscut;
    threshold = p.Results.threshold;

    if threshold <= 0 || threshold >= 0.9
        error('feature3d.m: Threshold must be between 0 and 0.9!');
    end

    if isscalar(diameter)
        diameter = single([diameter, diameter, diameter]);
    end
    extent = uint(diameter) + 1;
    extent = extent + mod(extent + 1, 2);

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
          extentHalf(1) + 1:extentHalf(1) + nx, ...
          extentHalf(2) + 1:extentHalf(2) + ny, ...
          extentHalf(3) + i) ...
          = image(:, :, i);
    end

    loc = llmx3d(a, separation, extentHalf);
    if loc == 0
        disp('No features found!');
        features = 0;
        return
    end

    nmax = numel(loc(:, 1));
    x = loc(:, 1);
    y = loc(:, 2);
    z = loc(:, 3);

    % TODO maybe make this conversion more obvious or even earlier in the
    % program for readabilty/maintainability
    % Here we specifically convert to double because MATLAB uses double for
    % indexing for stupid reasons. Which is extra funny because MATLAB does
    % this shit but can't implicitly convert types for arithmetic
    % operations.
    extent = double(extent);
    extentHalf = double(extentHalf);

    xl = x - extentHalf(1);
    xh = xl + extent(1) - 1;
    yl = y - extentHalf(2);
    yh = yl + extent(2) - 1;
    zl = z - extentHalf(3);
    zh = zl + extent(3) - 1;

    thresh = zeros(nmax, 1);

    rsq = lrsqd3d( ...
                  extent, ...
                  'yratio', diameter(2) / diameter(1), ...
                  'zratio', diameter(3) / diameter(1) ...
                 );
    mask = rsq < (diameter(1) / 2).^2 + 1;
    % rmask = (rsq .* mask) + (1 / 6);
    rmask = (rsq .* mask);

    [xIndices, yIndices, zIndices] = ...
        ndgrid(1:extent(1), 1:extent(2), 1:extent(3));

    xmask = mask .* mod(xIndices - 1, extent(1)) + 1;
    ymask = mask .* mod(yIndices - 1, extent(2)) + 1;
    zmask = mask .* mod(zIndices - 1, extent(3)) + 1;

    xmask(~mask) = 0;
    ymask(~mask) = 0;
    zmask(~mask) = 0;

    tops = a(sub2ind(size(a), x, y, z));
    if threshold > 0
        thresh = double(tops) * threshold;
    end

    if threshold > 0
        nthresh = zeros(nmax, 1, 'single');
        for i = 1:nmax
            region = a(xl(i):xh(i), yl(i):yh(i), zl(i):zh(i)) .* mask;
            nthresh(i) = sum(region(:) > thresh(i)) / nnz(region(:) > 0);
        end
    else
        nthresh = [];
    end

    m = zeros(nmax, 1, 'single');
    for i = 1:nmax
        region = a(xl(i):xh(i), yl(i):yh(i), zl(i):zh(i));
        localMask = mask(1:(xh(i) - xl(i) + 1), 1:(yh(i) - yl(i) + 1), 1:(zh(i) - zl(i) + 1));
        maskedRegion = (double(region) - thresh(i)) .* localMask;
        m(i) = sum(maskedRegion(maskedRegion > 0), 'all');
    end

    w = find(m > masscut);
    nmax = numel(w);
    if nmax == 0
        disp("feature3d.m: No features found!");
        features = 0;
        return
    end

    xl = xl(w);
    xh = xh(w);
    yl = yl(w);
    yh = yh(w);
    zl = zl(w);
    zh = zh(w);
    x = x(w);
    y = y(w);
    z = z(w);
    m = m(w);
    tops = tops(w);
    thresh = thresh(w);
    nthresh = nthresh(w);

    disp("feature3d.m: " + num2str(nmax) + " features found!");
    xc = zeros(nmax, 1, 'single');
    yc = zeros(nmax, 1, 'single');
    zc = zeros(nmax, 1, 'single');
    rg = zeros(nmax, 1, 'single');

    for i = 1:nmax
        region = double(a(xl(i):xh(i), yl(i):yh(i), zl(i):zh(i))) - double(thresh(i));
        localMask = rmask(1:(xh(i) - xl(i) + 1), 1:(yh(i) - yl(i) + 1), 1:(zh(i) - zl(i) + 1));
        region(region <= 0) = 0;
        rg(i) = sum(region .* double(localMask), 'all', 'double') / m(i);
    end

    for i = 1:nmax
        region = double(a(xl(i):xh(i), yl(i):yh(i), zl(i):zh(i))) - double(thresh(i));
        localXMask = xmask(1:(xh(i) - xl(i) + 1), 1:(yh(i) - yl(i) + 1), 1:(zh(i) - zl(i) + 1));
        localYMask = ymask(1:(xh(i) - xl(i) + 1), 1:(yh(i) - yl(i) + 1), 1:(zh(i) - zl(i) + 1));
        localZMask = zmask(1:(xh(i) - xl(i) + 1), 1:(yh(i) - yl(i) + 1), 1:(zh(i) - zl(i) + 1));
        region(region <= 0) = 0;
        xc(i) = sum(region .* double(localXMask), 'all', 'double');
        yc(i) = sum(region .* double(localYMask), 'all', 'double');
        zc(i) = sum(region .* double(localZMask), 'all', 'double');
    end

    xc = xc ./ m - ((extent(1) + 1) / 2);
    yc = yc ./ m - ((extent(2) + 1) / 2);
    zc = zc ./ m - ((extent(3) + 1) / 2);

    x = single(x) + xc - extentHalf(1);
    y = single(y) + yc - extentHalf(2);
    z = single(z) + zc - extentHalf(3);

    if threshold > 0
        features = [x, y, z, m, rg, tops, nthresh]';
    else
        features = [x, y, z, m, rg, tops]';
    end
end

function localMax = llmx3d(image, sep, pad)
    pad = double(pad);
    a = image;
    allmin = min(a(:));

    a(1, 1) = allmin;
    a = idlFix(bytscl(a));
    allmin = a(1, 1);

    nx = numel(a(:, 1, 1));
    ny = numel(a(1, :, 1));
    nz = numel(a(1, 1, :));
    bignum = nx * ny * nz;

    extent = idlFix(sep .* 2) + 1;
    extent = extent + mod(extent + 1, 2);
    rsq = lrsqd3d( ...
                  extent, ...
                  'yratio', sep(2) / sep(1), ...
                  'zratio', sep(3) / sep(1) ...
                 );
    mask = rsq < (sep(1)).^2;

    bmask = zeros(nx, ny, extent(3), "uint8");
    bmask(1:extent(1), 1:extent(2), :) = mask;
    extentHalf = double(idivide(extent, 2));
    imask = bignum - nx * ny * extentHalf(3) - nx * extentHalf(2) - extentHalf(1);
    imask = find(bmask > 0) + imask;

    percentile = single(0.7);

    hash = ones(nx, ny, nz, "uint8");
    % NOTE: due to bytscl being slightly different (NO IDEA WHY) ww differs
    % slightly.
    ww = find(a(:, :, pad(3) + 1:nz - pad(3)) > allmin) + (nx * ny * pad(3));
    nww = numel(ww);
    ss = idlSort(a(ww));
    s = ww(ss(long(percentile * single(nww)) + 1:end) + 1);
    s = [flip(s); 1];

    idx = 1;
    rr = s(idx);
    m = a(rr);
    r = 0;
    erwidx = numel(s);

    while true
        % Pre-calculate indices for the neighborhood check
        neighborIndices = mod(rr + imask - 2, bignum) + 1;
        actmax = max(a(neighborIndices));

        if m >= actmax
            r = [r; rr];
            hash(neighborIndices) = 0;
        else
            % Optimized neighborhood comparison
            w = a(neighborIndices) < m;
            if any(w)
                % Vectorized index calculation and bounds checking
                validMask = neighborIndices <= numel(hash);
                hash(neighborIndices(validMask & w)) = 0;
            end
        end

        while true
            idx = idx + 1;
            if idx >= erwidx || hash(s(idx)) == 1
                break
            end
        end

        if idx < erwidx
            rr = s(idx);
            m = a(s(idx));
        else
            m = allmin;
        end

        if m <= allmin
            break
        end
    end

    if numel(r) > 1
        r = r(2:end);
    else
        localMax = 0;
        return
    end

    r = long(r);
    nx = long(nx);
    ny = long(ny);

    x = mod(mod(r - 1, nx * ny), nx) + 1;
    y = idivide(mod(r - 1, nx * ny), nx) + 1;
    z = idivide(r - 1, nx * ny) + 1;

    w = find(x > pad(1) + 1 & x < nx - pad(1) & ...
             y > pad(2) + 1 & y < ny - pad(2) & ...
             z > pad(3) + 1 & z < nz - pad(3));
    if ~isempty(w)
        localMax = [x(w), y(w), z(w)];
    else
        localMax = 0;
    end

end

function r2 = lrsqd3d(extent, varargin)
    p = inputParser;
    addParameter(p, 'yratio', single(1));
    addParameter(p, 'zratio', single(1));
    parse(p, varargin{:});
    yratio = p.Results.yratio;
    zratio = p.Results.zratio;

    if isscalar(extent)
        extent = zeros(3, 1, "int16") + extent;
    end

    x = extent(1);
    y = extent(2);
    z = extent(3);

    r2 = zeros(x, y, z, "single");
    xc = single(x - 1) / 2;
    yc = single(y - 1) / 2;
    zc = single(z - 1) / 2;

    yi = ones(x, 1, "single");
    xi = ones(y, 1, "single");

    xa = (single(0:x - 1)' - xc);
    xa = xa.^2;
    ya = (single(0:y - 1)' - yc) ./ yratio;
    ya = ya.^2;
    za = (single(0:z - 1)' - zc) ./ zratio;
    za = za.^2;

    for i = 1:z
        % I might create a matmal function if it is used more often because
        % IDL's ## operator is a bit confusing and not very well documented
        % (a lot of implicit behavior).
        r2(:, :, i) = (xa * xi') + (yi * ya') + za(i);
    end
end
