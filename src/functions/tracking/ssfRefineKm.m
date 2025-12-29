function fchi = ssfRefineKm(a, f, extent, varargin)
    p = inputParser;
    addParameter(p, 'ssf', []);
    addParameter(p, 'sigma', 1);
    addParameter(p, 'precision', 100);
    addParameter(p, 'filter', false);
    addParameter(p, 'rAllowed', 1);
    addParameter(p, 'duplicates', []);
    addParameter(p, 'fix', false);
    addParameter(p, 'address', []);
    addParameter(p, 'cal', [0.105, 0.1059, 0.2, 0.78]');
    parse(p, varargin{:});

    ssf = p.Results.ssf;
    sigma = p.Results.sigma;
    precision = p.Results.precision;
    filterFlag = p.Results.filter;
    rAllowed = p.Results.rAllowed;
    duplicates = p.Results.duplicates;
    fixFlag = p.Results.fix;
    address = p.Results.address;
    cal = p.Results.cal;

    alpha = 1.0;

    if ~isempty(address)
        error('ssfRefineKm.m: address keyword not yet supported');
    else
        boxsize = [size(a, 1), size(a, 2), size(a, 3)];
    end

    cl = ceil(extent / 2);
    fcl = eclip(f, [[1, cl(1), boxsize(1) - cl(1) - 1]; ...
                     [2, cl(2), boxsize(2) - cl(2) - 1]; ...
                     [3, cl(3), boxsize(3) - cl(3) - 1]]);
    fprintf('Clipped features to: [%d, %d], [%d, %d], [%d, %d]\n', ...
            cl(1), boxsize(1) - cl(1) - 1, cl(2), boxsize(2) - cl(2) - 1, ...
            cl(3), boxsize(3) - cl(3) - 1);
    nparts = size(fcl, 2);
    id = single(1:nparts);
    junk = fcl(4:end, :);
    fint = [fcl(1:3, :); id];
    fint(1:3, :) = round(fint(1:3, :));

    coorderr = zeros(6, nparts, 'single');

    if filterFlag
        for ii = 1:size(a, 3)
            a(:, :, ii) = medfilt2(a(:, :, ii), [3, 3]);
        end
    end

    if ~isempty(ssf)
    else
        fprintf('%% ssf_refine: Generating ssf\n');
        ssf = extractSsfKm(a, fcl, extent);
    end
    ssfraw = ssf;

    rchop = floor(extent / 2);
    ex = rchop;

    for ii = 1:size(ssf, 1)
        for jj = 1:size(ssf, 2)
            for kk = 1:size(ssf, 3)
                if (single(ii - 1) - rchop(1))^2 / (rchop(1))^2 + ...
                   (single(jj - 1) - rchop(2))^2 / (rchop(2))^2 + ...
                   (single(kk - 1) - rchop(3))^2 / (rchop(3))^2 >= rAllowed
                    ssf(ii, jj, kk) = 0;
                end
            end
        end
    end

    if max(ssf(:)) > 255
        ssf = ((ssf - min(ssf(:))) / (max(ssf(:)) - min(ssf(:)))) * (1024.0 - 1e-4);
    else
        ssf = bytscl(ssf);
    end

    fprintf('%% ssf_refine: Generated ssf\n');

    wh = find(ssf > 0);
    n = numel(wh);

    iterate = [2, 2, 2];
    ncol = 2 * iterate(1) + 1;
    numIter = ncol * ncol * ncol;

    sumsq = zeros(ncol, ncol, ncol, nparts, 'single');
    chiB2 = zeros(size(sumsq), 'single');
    nb = zeros(size(sumsq), 'single');
    whmin = zeros(2, nparts, 'int32');
    whsumsqmin = zeros(2, nparts, 'int32');
    scale = zeros(nparts, 1, 'single');
    fmod = [single(0:ncol - 1)' - iterate(1), ...
            single(0:ncol - 1)' - iterate(2), ...
            single(0:ncol - 1)' - iterate(3)];

    fnew = zeros(3, nparts, 'single');
    fchi = fnew;
    bestchi = fnew(1, :);
    temp = fnew;
    chitemp = idlFix(temp);
    feat = zeros(2 * ex(1) + 1, 2 * ex(2) + 1, 2 * ex(3) + 1, 'single');

    for i = 1:nparts
        if mod(i - 1, 100) == 0
            fprintf('%% ssf_refine: Testing chi-squared on grid %d of %d\n', i - 1, nparts - 1);
        end

        for j = 1:ncol
            for k = 1:ncol
                for l = 1:ncol
                    xIdx = fint(1, i) + fmod(j, 1) - ex(1);
                    xEnd = fint(1, i) + fmod(j, 1) + ex(1);
                    yIdx = fint(2, i) + fmod(k, 2) - ex(2);
                    yEnd = fint(2, i) + fmod(k, 2) + ex(2);
                    zIdx = fint(3, i) + fmod(l, 3) - ex(3);
                    zEnd = fint(3, i) + fmod(l, 3) + ex(3);

                    if xIdx >= 1 && xEnd <= boxsize(1) && ...
                       yIdx >= 1 && yEnd <= boxsize(2) && ...
                       zIdx >= 1 && zEnd <= boxsize(3)
                        feat = single(a(xIdx:xEnd, yIdx:yEnd, zIdx:zEnd));
                        if max(feat(wh)) > 0
                            scale(i) = single(max(ssf(wh))) / single(max(feat(wh)));
                        else
                            scale(i) = 1;
                        end
                        feat = feat * scale(i);
                        sumsq(j, k, l, i) = total((single(ssf(wh)) - single(feat(wh))).^2) / n / (sigma^2);

                        wh3 = find(abs(single(ssf) - single(feat)) <= alpha * sigma * scale(i) & ssf > 0);
                        if ~isempty(wh3)
                            nb(j, k, l, i) = numel(wh3);
                            chiB2(j, k, l, i) = total((single(ssf(wh3)) - single(feat(wh3))).^2) / nb(j, k, l, i);
                        end
                    else
                        feat(:) = -100;
                        sumsq(j, k, l, i) = 100000;
                    end
                end
            end
        end

        [~, whminIdx] = min(chiB2(:, :, :, i), [], 'all', 'linear');
        [~, whsumsqminIdx] = min(sumsq(:, :, :, i), [], 'all', 'linear');
        whsumsqmin(1, i) = whsumsqminIdx;
        [xm, ym, zm] = whereToMulti(sumsq(:, :, :, i), whsumsqminIdx - 1);
        xm = xm + 1;
        ym = ym + 1;
        zm = zm + 1;

        xslice = reshape(sumsq(:, ym, zm, i), ncol, 1);
        yslice = reshape(sumsq(xm, :, zm, i), ncol, 1);
        zslice = reshape(sumsq(xm, ym, :, i), ncol, 1);

        dx = monotonic(diff(xslice), 'condition', 0.1);
        dy = monotonic(diff(yslice), 'condition', 0.1);
        dz = monotonic(diff(zslice), 'condition', 0.1);

        if dx == 0 || dy == 0 || dz == 0
            whsumsqmin(1, i) = 63;
            whsumsqmin(2, i) = 2;
            [x, y, z] = whereToMulti(sumsq(:, :, :, i), 62);
            chitemp(1, i) = x + 1;
            chitemp(2, i) = y + 1;
            chitemp(3, i) = z + 1;
        end

        [x, y, z] = whereToMulti(sumsq(:, :, :, i), whsumsqminIdx - 1);
        chitemp(1, i) = x + 1;
        chitemp(2, i) = y + 1;
        chitemp(3, i) = z + 1;
    end

    chitemp = double(chitemp);
    if fixFlag
        w = find(whsumsqmin(2, :) == 0);
        nw = find(whsumsqmin(2, :) ~= 0);
        check = fint(:, nw);
        fint(:, nw) = 0;
        for i = 1:3
            fchi(i, w) = fint(i, w) - iterate(i) + chitemp(i, w);
            fchi(i, nw) = 0;
        end
    else
        newparts = nparts;
        for i = 1:3
            fchi(i, :) = fint(i, :) - iterate(i) + chitemp(i, :);
        end
    end

    curve = zeros(3, ncol, nparts, 'single');

    for i = 1:nparts
        bestchi(i) = sumsq(chitemp(1, i), chitemp(2, i), chitemp(3, i), i);
        curve(1, :, i) = reshape(sumsq(:, chitemp(2, i), chitemp(3, i), i), 1, ncol);
        curve(2, :, i) = reshape(sumsq(chitemp(1, i), :, chitemp(3, i), i), 1, ncol);
        curve(3, :, i) = reshape(sumsq(chitemp(1, i), chitemp(2, i), :, i), 1, ncol);
    end

    flags = zeros(4, nparts, 'single');

    wx = find(curve(1, :, :) == 100000);
    wy = find(curve(2, :, :) == 100000);
    wz = find(curve(3, :, :) == 100000);
    nw = [numel(wx), numel(wy), numel(wz)];

    for i = 1:3
        if nw(i) > 0
            if i == 1
                w = wx;
            elseif i == 2
                w = wy;
            else
                w = wz;
            end
            ww = zeros(2, nw(i), 'single');
            ww(1, :) = idlFix(mod(w - 1, ncol));
            ww(2, :) = idlFix((w - 1) / ncol);
            u = uniq(ww(2, :));
            uu = u - circshift(u, 1);
            if u(1) == 1
                uu(1) = 2;
            else
                uu(1) = 1;
            end
            flags(i, ww(2, u)) = uu;
        end
    end

    for i = 1:nparts
        flags(4, i) = total(flags(1:3, i));
    end
    edge = find(flags(4, :) ~= 0);
    nedge = numel(edge);
    bulk = find(flags(4, :) == 0);

    fintedge = fint(:, edge);
    fintbulk = fint(:, bulk);

    fnew = idlFix(fnew);
    fchi = idlFix(fchi);

    fprintf('%% ssf_refine: Finished finding minimum of hypersurface to nearest pixel\n');

    whMin = zeros(3, nparts, 'single');
    interpolationError = zeros(3, nparts, 'single');
    subpix = zeros(3, precision + 1, 'single');
    err = zeros(3, precision + 1, 'single');

    fchi = single(fchi);
    chisq = zeros(nparts, 1, 'single');

    for feat = 1:nedge
        if feat == 1
            fprintf('Dealing first with particles at the edges\n');
        end

        if fchi(1, fintedge(4, feat)) ~= 0
            for k = 1:3
                if flags(k, fintedge(4, feat)) <= 1
                    if flags(k, fintedge(4, feat)) == 0
                        ina = single(0:numel(curve(k, :, fintedge(4, feat))) - 1);
                        arr = curve(k, :, fintedge(4, feat));
                        arr = arr(:);

                        for i = 1:precision + 1
                            adjust = single(i - 1) / single(precision) - 0.5;
                            eval = chitemp(k, fintedge(4, feat)) + adjust;
                            [res, error] = polint(ina, arr, eval);
                            subpix(k, i) = res;
                            err(k, i) = error;
                        end
                    else
                        wti = find(curve(k, :, fintedge(4, feat)) ~= 100000);
                        ina = single(0:numel(wti) - 1) + wti(1) - 1;
                        arr = curve(k, wti, fintedge(4, feat));
                        arr = arr(:);

                        for i = 1:precision + 1
                            adjust = single(i - 1) / single(precision) - 0.5;
                            eval = chitemp(k, fintedge(4, feat)) + adjust;
                            [res, error] = polint(ina, arr, eval);
                            subpix(k, i) = res;
                            err(k, i) = error;
                        end
                    end
                end
            end

            for k = 1:3
                xcoo = single(0:precision);
                [p, fro] = idlPolyfitWithChisq(xcoo, subpix(k, :), 2);
                chisq(fintedge(4, feat)) = fro;
                newmin = (-1 * p(2)) / (2 * p(3));
                difference = newmin / precision - 0.5;
                wmin = find(subpix(k, :) == min(subpix(k, :)));
                if numel(wmin) > 0
                    wm = mean(wmin);
                else
                    wm = wmin(1);
                end
                if p(3) < 0 || abs(difference) > 1.5 || chisq(fintedge(4, feat)) > 0
                    whMin(k, fintedge(4, feat)) = wm;
                else
                    whMin(k, fintedge(4, feat)) = newmin;
                end

                p(1) = p(1) + 2 * ((p(2)^2 - 4 * p(1) * p(3)) / (4 * p(3)));
                x1 = (-p(2) - sqrt(p(2)^2 - 4 * p(1) * p(3))) / (2 * p(3));
                x2 = (-p(2) + sqrt(p(2)^2 - 4 * p(1) * p(3))) / (2 * p(3));
                coorderr(2 * k - 1, fintedge(4, feat)) = (abs(x1) + abs(x2)) / (2 * precision);
                coorderr(2 * k, fintedge(4, feat)) = fro;
            end
        end
    end

    for feat = 1:newparts - nedge
        if mod(feat - 1, 100) == 0
            fprintf('%% ssf_refine: Finding minimum of hypersurface by interpolation %d of %d\n', feat - 1, newparts - nedge - 1);
        end

        if fchi(1, fintbulk(4, feat)) ~= 0
            for k = 1:3
                ina = single(0:numel(curve(k, :, fintbulk(4, feat))) - 1);
                arr = curve(k, :, fintbulk(4, feat));
                arr = arr(:);

                for i = 1:precision + 1
                    adjust = single(i - 1) / single(precision) - 0.5;
                    eval = chitemp(k, fintbulk(4, feat)) + adjust;
                    [res, error] = polint(ina, arr, eval);
                    subpix(k, i) = res;
                    err(k, i) = error;
                end
            end

            for k = 1:3
                xcoo = single(0:precision);
                [p, fro] = idlPolyfitWithChisq(xcoo, subpix(k, :), 2);
                chisq(fintbulk(4, feat)) = fro;
                newmin = (-1 * p(2)) / (2 * p(3));
                difference = newmin / precision - 0.5;
                wmin = find(subpix(k, :) == min(subpix(k, :)));
                if numel(wmin) > 0
                    wm = mean(wmin);
                else
                    wm = wmin(1);
                end
                if p(3) < 0 || abs(difference) > 1.5 || chisq(fintbulk(4, feat)) > 0
                    whMin(k, fintbulk(4, feat)) = wm;
                else
                    whMin(k, fintbulk(4, feat)) = newmin;
                end

                p(1) = p(1) + 2 * ((p(2)^2 - 4 * p(1) * p(3)) / (4 * p(3)));
                x1 = (-p(2) - sqrt(p(2)^2 - 4 * p(1) * p(3))) / (2 * p(3));
                x2 = (-p(2) + sqrt(p(2)^2 - 4 * p(1) * p(3))) / (2 * p(3));
                coorderr(2 * k - 1, fintbulk(4, feat)) = (abs(x1) + abs(x2)) / (2 * precision);
                coorderr(2 * k, fintbulk(4, feat)) = fro;
            end
        end
    end

    for part = 1:nparts
        w = find(fchi(1, :) == 0);
        for k = 1:3
            fchi(k, part) = fchi(k, part) + whMin(k, part) / precision - 0.5;
        end
        fchi(1:3, w) = 0;
    end

    for k = 1:3
        for featIdx = 1:nedge
            if flags(k, fintedge(4, featIdx)) > 1
                fchi(k, fintedge(4, featIdx)) = fcl(k, fintedge(4, featIdx));
            end
        end
    end

    if fixFlag
        warning('ssfRefineKm.m: fix keyword not fully implemented - ssf_refine_big not available');
        fchi = [fchi; reshape(bestchi, 1, numel(fcl(1, :))); ...
                coorderr(1, :); coorderr(3, :); coorderr(5, :); junk];
        fchi = [fchi; zeros(1, size(fchi, 2), 'single')];
    else
        fchi = [fchi; reshape(bestchi, 1, numel(fcl(1, :))); ...
                coorderr(1, :); coorderr(3, :); coorderr(5, :); junk];
    end

    if ~isempty(duplicates)
        warning('ssfRefineKm.m: duplicates keyword not yet implemented');
    end

    fchi = eclip(fchi, [[1, cl(1), boxsize(1) - cl(1) - 1]; ...
                         [2, cl(2), boxsize(2) - cl(2) - 1]; ...
                         [3, cl(3), boxsize(3) - cl(3) - 1]]);
end

