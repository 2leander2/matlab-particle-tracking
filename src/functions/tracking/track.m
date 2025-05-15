function res = track(xyzs, maxdisp, varargin)
    p = inputParser;
    addParameter(p, 'inipos', []);
    addParameter(p, 'memory', 0);
    addParameter(p, 'dim', []);
    addParameter(p, 'goodenough', []);
    addParameter(p, 'verbose', false);
    addParameter(p, 'quiet', false);
    parse(p, varargin{:});

    inipos = p.Results.inipos;
    memory = p.Results.memory;
    dim = p.Results.dim;
    goodenough = p.Results.goodenough;
    verbose = p.Results.verbose;
    quiet = p.Results.quiet;

    dd = long(size(xyzs, 1));
    if isempty(dim)
        dim = min(dd, 2);
    end

    t = xyzs(dd, :)';
    st = diff(t);
    if any(st < 0)
        warning('track.m: Times are not monotonically increasing!');
    end

    w = find(st > 0);
    z = long(numel(w));
    if z == 0
        warning('track.m: All data have the same time stamp!');
    end

    z = z + 1;

    if sum(st(w) ~= st(w(1))) ~= 0
        warning('track.m: Times are not evenly gridded!');
    end

    res = int32(uniq(t));
    res = res + 1;
    res = [1; res; numel(t) + 1];

    ngood = res(2) - res(1);
    eyes = long(0:ngood - 1)' + res(1);

    if ~isempty(inipos)
        pos = inipos(1:dim, :);
        istart = 1;
        n = numel(pos(1, :));
    else
        pos = xyzs(1:dim, eyes);
        istart = 2;
        n = ngood;
    end

    zspan = 50;
    if n > 200
        zspan = 20;
    end
    if n > 500
        zspan = 10;
    end

    resx = zeros(n, zspan, 'int32');
    bigresx = zeros(n, z, 'int32');
    mem = zeros(n, 1, 'int32');
    uniqid = single(1:n)';
    maxid = n + 1;
    olist = single([1; 1]);

    if ~isempty(goodenough)
        dumphash = zeros(n, 1, "uint8");
        nvalid = zeros(n, 1, "int16");
    end

    if isempty(inipos)
        resx(:, 1) = eyes;
        if ~isempty(goodenough)
            nvalid = nvalid + 1;
        end
    end

    scriptFileDir = fileparts(mfilename('fullpath'));
    relSrcFile = 'trackInnerMex.cpp';

    [mexSuccess, ~] = buildMexIfNeeded(relSrcFile, scriptFileDir);
    if ~mexSuccess
        warning(['track.m: Failed to build the required MEX file. ', ...
                 'Fallback to MATLAB code, will be slower.']);
    end

    maxdisq = maxdisp^2;
    % verbose is set on top

    notnsqrd = (sqrt(single(n * ngood)) >= 200) && (dim < 7);
    if notnsqrd
        cube = zeros(dim, 3^dim, 'int32');
        for d = 1:dim
            numb = 0;
            for j = 1:(3^(d - 1)):(3^dim)
                cube(d, j:j + (3^(d - 1) - 1)) = numb + 1;
                numb = mod(numb + 1, 3);
            end
        end

        volume = 1;
        for d = 1:dim
            [minn, maxx] = bounds(xyzs(d, w), "all");
            volume = volume * (maxx - minn);
        end
        % TODO: extract max to idlMax because of implicit type casting differences.
        blocksize = max(maxdisp, (single(volume) / ...
                                  (single(20) * single(ngood)))^(single(1) / single(dim)));
    end

    for i = istart:z
        ispan = mod(i - 1, zspan) + 1;

        m = res(i + 1) - res(i);
        eyes = int32(0:m - 1)' + res(i);

        if m > 0
            xyi = xyzs(1:dim, eyes);
            found = zeros(m, 1, 'uint8'); % Could be a logical array.

            if notnsqrd
                abi = long(xyi ./ blocksize);
                abpos = long(pos ./ blocksize);
                si = ones(m, 1, 'int32');
                spos = ones(n, 1, 'int32');
                dimm = zeros(dim, 1, 'int32');
                coff = int32(1);
                for j = 1:dim
                    [minn, maxx] = bounds([abi(j, :), abpos(j, :)], "all");
                    abi(j, :) = abi(j, :) - minn;
                    abpos(j, :) = abpos(j, :) - minn;
                    dimm(j) = maxx - minn + 1;
                    si = si + abi(j, :)' * coff;
                    spos = spos + abpos(j, :)' * coff;
                    coff = coff * dimm(j);
                end
                nblocks = coff;

                cub = cube;
                deg = find(dimm < 3);
                if ~isempty(deg)
                    for j = 1:numel(deg)
                        cub = cub(:, cub(deg(j), :) < dimm(deg(j)));
                    end
                end

                scube = zeros(size(cub, 2), 1, 'int32');
                coff = int32(1);
                for j = 1:dim
                    % Tranpose because of implicit expansion (1)
                    scube = scube + (cub(j, :) - 1)' .* coff';
                    coff = coff .* dimm(j);
                end

                coff = int32(1);
                for j = 1:dim
                    if dimm(j) >= 3
                        scube = scube - coff'; % See above (1)
                    end
                    coff = coff .* dimm(j);
                end
                scube = mod(scube + nblocks, nblocks);

                isort = long(idlSort(si));

                strt = zeros(nblocks, 1, 'int16');
                fnsh = ones(nblocks, 1, 'int16');
                for j = 1:m
                    if strt(si(isort(j))) == 0
                        strt(si(isort(j))) = j;
                        fnsh(si(isort(j))) = j;
                    else
                        fnsh(si(isort(j))) = j;
                    end
                end

                if mexSuccess
                    [rowtot, coltot, which1] = ...
                      trackInnerMex(m, n, xyi, pos, scube, spos, nblocks, strt, fnsh, isort, maxdisq);
                else
                    [rowtot, coltot, which1] = ...
                      trackInner(m, n, xyi, pos, scube, spos, nblocks, strt, fnsh, isort, maxdisq);
                end

                ntrk = idlFix(n - sum(rowtot == 0));
                w = find(rowtot == 1);
                if ~isempty(w)
                    ww = find(coltot(which1(w)) == 1);
                    if ~isempty(ww)
                        ndx = w(ww);
                        resx(ndx, ispan) = eyes(which1(ndx));
                        found(which1(ndx)) = 1;
                        rowtot(ndx) = 0;
                        coltot(which1(ndx)) = 0;
                    end
                end
                labely = find(rowtot > 0);
                if ~isempty(labely)
                    labelx = find(coltot > 0);
                    nontrivial = 1;
                else
                    nontrivial = 0;
                end
            else
                % TODO: check this branch, need to adjust input
                % such that notnsqrd is false.
                warning('track.m: This branch is untested.');
                wh = find(pos(1, :) >= 0);
                ntrack = numel(wh);
                if ntrack == 0
                    warning('track.m: No valid particles to track!');
                end
                xmat = mod(repmat((0:m - 1)', 1, ntrack), m) + 1;
                ymat = mod(repmat(0:ntrack - 1, m, 1), ntrack) + 1;
                dq = zeros(m, ntrack, 'single');
                for d = 1:dim
                    x = xyi(d, :)';
                    y = pos(d, wh)';
                    if d == 1
                        dq = (x(xmat) - y(ymat)).^2;
                    else
                        dq = dq + (x(xmat) - y(ymat)).^2;
                    end
                end
                ltmax = dq < maxdisq;
                rowtot = zeros(n, 1, 'int16');
                rowtot(wh) = sum(ltmax, 1)';
                if ntrack > 1
                    coltot = sum(ltmax, 2);
                else
                    coltot = ltmax;
                end
                which1 = zeros(n, 1, 'int16');
                for j = 1:ntrack
                    [~, w] = max(ltmax(:, j));
                    which1(wh(j)) = w;
                end
                ntrk = int16(n - sum(rowtot == 0));
                w = find(rowtot == 1);
                if ~isempty(w)
                    ndx = w(coltot(which1(w)) == 1);
                    if ~isempty(ndx)
                        resx(ndx, ispan) = eyes(which1(ndx))';
                        found(which1(ndx)) = 1;
                        rowtot(ndx) = 0;
                        coltot(which1(ndx)) = 0;
                    end
                end
                labely = find(rowtot > 0);
                if ~isempty(labely)
                    labelx = find(coltot > 0);
                    nontrivial = 1;
                else
                    nontrivial = 0;
                end
            end

            if nontrivial
                xdim = numel(labelx);
                ydim = numel(labely);

                bonds = ones(2, 1, 'int32');
                bondlen = single(0.0);
                for j = 1:ydim
                    distq = zeros(xdim, 1, 'single');
                    for d = 1:dim
                        distq = distq + (xyi(d, labelx) - pos(d, labely(j)))'.^2; % (1)
                    end
                    w = find(distq < maxdisq);
                    ngood = numel(w);
                    bonds = [bonds, [w'; zeros(1, ngood) + j]];
                    bondlen = [bondlen; distq(w)];
                end
                bonds = bonds(:, 2:end);
                bondlen = bondlen(2:end);
                numbonds = size(bonds, 2);
                mbonds = bonds;

                if max(xdim, ydim) < 4
                    nclust = 1;
                    maxsz = 0;
                    mxsz = xdim;
                    mysz = ydim;
                    bmap = zeros(numbonds, 1, 'int32') - 1;
                else
                    lista = ones(numbonds, 1, 'int16');
                    listb = ones(numbonds, 1, 'int16');
                    nclust = 0;
                    maxsz = 0;
                    thru = xdim;

                    while thru ~= 0
                        w = find(bonds(2, :) >= 1);
                        lista(1) = bonds(2, w(1));
                        listb(1) = bonds(1, w(1));
                        bonds(:, w(1)) = -(nclust + 1);
                        adda = 1;
                        addb = 1;
                        donea = 0;
                        doneb = 0;
                        while (donea ~= adda) || (doneb ~= addb)
                            if donea ~= adda
                                w = find(bonds(2, :) == lista(donea + 1));
                                ngood = numel(w);
                                if ngood > 0
                                    listb(addb + 1:addb + ngood) = bonds(1, w);
                                    bonds(:, w) = -(nclust + 1);
                                    addb = addb + ngood;
                                end
                                donea = donea + 1;
                            end
                            if doneb ~= addb
                                w = find(bonds(1, :) == listb(doneb + 1));
                                ngood = numel(w);
                                if ngood > 0
                                    lista(adda + 1:adda + ngood) = bonds(2, w);
                                    bonds(:, w) = -(nclust + 1);
                                    adda = adda + ngood;
                                end
                                doneb = doneb + 1;
                            end
                        end

                        xsz = numel(uniq(listb(1:doneb), idlSort(listb(1:doneb))));
                        ysz = numel(uniq(lista(1:donea), idlSort(lista(1:donea))));

                        if xsz * ysz > maxsz
                            maxsz = xsz * ysz;
                            mxsz = xsz;
                            mysz = ysz;
                        end
                        thru = thru - xsz;
                        nclust = nclust + 1;
                    end
                    bmap = reshape(bonds(1, :), 1, []);
                end
                if verbose
                    if nclust > 1
                        plural = 's';
                    else
                        plural = '';
                    end
                    fprintf('track.m: %d: Permuting %d networks%s\n', i, nclust, plural);
                    fprintf('track.m: %d: Max. network: %d x %d\n', i, mxsz, mysz);
                end

                for nc = 1:nclust
                    w = find(bmap == -nc);
                    nbonds = numel(w);
                    bonds = mbonds(:, w);
                    lensq = bondlen(w);

                    uold = bonds(1, uniq(bonds(1, :), idlSort(bonds(1, :))));
                    nold = numel(uold);
                    unew = bonds(2, uniq(bonds(2, :)));
                    nnew = numel(unew);

                    if nnew > 5
                        % TODO: check this branch, not reached yet.
                        warning('track.m: This branch is untested.');
                        rnsteps = 1;
                        for ii = 1:nnew
                            rnsteps = rnsteps * numel(find(bonds(2, :) == unew(ii)));
                            if rnsteps > 5e4
                                warning('track.m: Difficult combinatorics encountered.');
                            end
                            if rnsteps > 2e5
                                error('track.m: Excessive Combinatorics! Try reducing maxdisp.');
                            end
                        end
                    end

                    st = ones(nnew, 1, 'int16');
                    fi = ones(nnew, 1, 'int16');
                    h = ones(nbonds, 1, 'int16');
                    ok = ones(nold, 1, 'int16');
                    nlost = max(nnew - nold, 0);

                    for ii = 1:nold
                        h(bonds(1, :) == uold(ii)) = ii;
                    end

                    st(1) = 1;
                    fi(nnew) = nbonds;
                    if nnew > 1
                        sb = bonds(2, :).';
                        sbr = circshift(sb, 1);
                        sbl = circshift(sb, -1);
                        st(2:end) = find(sb(2:end) ~= sbr(2:end)) + 1;
                        fi(1:nnew - 1) = find(sb(1:nbonds - 1) ~= sbl(1:nbonds - 1));
                    end

                    checkflag = 0;
                    while true
                        pt = st - 1;
                        lost = zeros(nnew, 1, 'int16');
                        who = 1;
                        losttot = 0;
                        mndisq = nnew * maxdisq;

                        while true
                            if pt(who) ~= fi(who)
                                w = find(ok(h((pt(who) + 1):(fi(who)))));
                                ngood = numel(w);
                                if ngood > 0
                                    if pt(who) ~= st(who) - 1
                                        ok(h(pt(who))) = 1;
                                    end
                                    pt(who) = pt(who) + w(1);
                                    ok(h(pt(who))) = 0;
                                    if who == nnew
                                        ww = find(lost == 0);
                                        dsq = sum(lensq(pt(ww))) + losttot * maxdisq;
                                        if dsq < mndisq
                                            minbonds = pt(ww);
                                            mndisq = dsq;
                                        end
                                    else
                                        who = who + 1;
                                    end
                                else
                                    if ~lost(who) && (losttot ~= nlost)
                                        lost(who) = 1;
                                        losttot = losttot + 1;
                                        if pt(who) ~= st(who) - 1
                                            ok(h(pt(who))) = 1;
                                        end
                                        if who == nnew
                                            ww = find(lost == 0);
                                            dsq = sum(lensq(pt(ww))) + losttot * maxdisq;

                                            if dsq < mndisq
                                                minbonds = pt(ww);
                                                mndisq = dsq;
                                            end
                                        else
                                            who = who + 1;
                                        end
                                    else
                                        if pt(who) ~= st(who) - 1
                                            ok(h(pt(who))) = 1;
                                        end
                                        pt(who) = st(who) - 1;
                                        if lost(who)
                                            lost(who) = 0;
                                            losttot = losttot - 1;
                                        end
                                        who = who - 1;
                                    end
                                end
                            else
                                if ~lost(who) && (losttot ~= nlost)
                                    lost(who) = 1;
                                    losttot = losttot + 1;
                                    if pt(who) ~= st(who) - 1
                                        ok(h(pt(who))) = 1;
                                    end
                                    if who == nnew
                                        ww = find(lost == 0);
                                        dsq = sum(lensq(pt(ww))) + losttot * maxdisq;

                                        if dsq < mndisq
                                            minbonds = pt(ww);
                                            mndisq = dsq;
                                        end
                                    else
                                        who = who + 1;
                                    end
                                else
                                    if pt(who) ~= st(who) - 1
                                        ok(h(pt(who))) = 1;
                                    end
                                    pt(who) = st(who) - 1;
                                    if lost(who)
                                        lost(who) = 0;
                                        losttot = losttot - 1;
                                    end
                                    who = who - 1;
                                end
                            end
                            if who == 0
                                break
                            end
                        end

                        checkflag = checkflag + 1;
                        if checkflag == 1
                            plost = min(idlFix(mndisq / maxdisq), nnew) - 1;
                            if plost > nlost
                                nlost = plost;
                            else
                                checkflag = 2;
                            end
                        end
                        if checkflag == 2
                            break
                        end
                    end
                    resx(labely(bonds(2, minbonds)), ispan) = eyes(labelx(bonds(1, minbonds)));
                    found(labelx(bonds(1, minbonds))) = 1;
                end
            elseif verbose
                fprintf('track.m: %d: Only trivial networks\n', i);
            end

            w = find(resx(:, ispan) >= 1);
            if ~isempty(w)
                pos(:, w) = xyzs(1:dim, resx(w, ispan));
                if ~isempty(goodenough)
                    nvalid(w) = nvalid(w) + 1;
                end
            end

            newguys = find(found == 0);
            nnew = numel(newguys);
            if nnew > 0 && isempty(inipos)
                newarr = zeros(nnew, zspan, 'single');
                resx = [resx; newarr];
                resx(n + 1:end, ispan) = eyes(newguys);
                pos = [pos, xyzs(1:dim, eyes(newguys))];
                mem = [mem; zeros(nnew, 1, 'single')];
                uniqid = [uniqid; single(0:nnew - 1)' + single(maxid)];
                maxid = maxid + nnew;
                if ~isempty(goodenough)
                    dumphash = [dumphash; zeros(nnew, 1, 'uint8')];
                    nvalid = [nvalid; ones(nnew, 1, 'int16')];
                end
                n = n + nnew;
            end
        end

        w = find(resx(:, ispan) ~= 0);
        if ~isempty(w)
            mem(w) = 0;
        end
        mem = mem + long(resx(:, ispan) == 0);

        wlost = find(mem == memory + 1);
        nlost = numel(wlost);
        if nlost > 0
            pos(:, wlost) = -maxdisp + 1;
            if ~isempty(goodenough)
                wdump = find(nvalid(wlost) < goodenough);
                ndump = numel(wdump);
                if ndump > 0
                    dumphash(wlost(wdump)) = 1;
                end
            end
        end

        if ispan == zspan || i == z
            nold = size(bigresx, 1);
            nnew = n - nold;
            if nnew > 0
                newarr = zeros(nnew, z, 'single');
                bigresx = [bigresx; newarr];
            end
            if ~isempty(goodenough)
                if sum(dumphash) > 0
                    wkeep = find(dumphash == 0);
                    resx = resx(wkeep, :);
                    bigresx = bigresx(wkeep, :);
                    pos = pos(:, wkeep);
                    mem = mem(wkeep);
                    uniqid = uniqid(wkeep);
                    nvalid = nvalid(wkeep);
                    n = int32(numel(wkeep));
                    dumphash = zeros(n, 1, 'uint8');
                end
            end
            if ~verbose && ~quiet
                fprintf('track.m: %d of %d done. Tracking %d particles, %d tracks total.\n', ...
                        i, z, ntrk, n);
            end
            bigresx(:, i - ispan + 1:i) = resx(:, 1:ispan);
            resx = zeros(n, zspan, 'int32');

            wpull = find(pos(1, :) == -maxdisp + 1);
            npull = numel(wpull);
            if npull > 0
                % pos(1, wpull) = -2 * (maxdisp - 1); % This is also commented out in IDL
                lillist = single([1; 1]);
                for ipull = 1:npull
                    wpull2 = find(bigresx(wpull(ipull), :) ~= 0);
                    npull2 = numel(wpull2);
                    lillist = [lillist, ...
                               [bigresx(wpull(ipull), wpull2); ...
                                ones(1, npull2, 'single') * uniqid(wpull(ipull))]];
                end
                olist = [olist, lillist(:, 2:end)];
            end
            wkeep = find(pos(1, :) >= 1);
            nkeep = numel(wkeep);
            if nkeep == 0
                error('track.m: No valid particles to track!');
            end
            resx = resx(wkeep, :);
            bigresx = bigresx(wkeep, :);
            pos = pos(:, wkeep);
            mem = mem(wkeep);
            uniqid = uniqid(wkeep);
            n = int32(nkeep);
            dumphash = zeros(nkeep, 1, 'uint8');
            if ~isempty(goodenough)
                nvalid = nvalid(wkeep);
            end
        end
    end

    if ~isempty(goodenough)
        nvalid = sum(bigresx >= 1, 2);
        wkeep = find(nvalid >= goodenough);
        nkeep = numel(wkeep);
        if nkeep < n
            bigresx = bigresx(wkeep, :);
            n = nkeep;
            uniqid = uniqid(wkeep);
            pos = pos(:, wkeep);
        end
    end

    wpull = find(pos(1, :) ~= -2 * (maxdisp - 1));
    npull = numel(wpull);
    if npull > 0
        lillist = single([1; 1]);
        for ipull = 1:npull
            wpull2 = find(bigresx(wpull(ipull), :) ~= 0);
            npull2 = numel(wpull2);
            lillist = [lillist, ...
                       [bigresx(wpull(ipull), wpull2); ...
                        ones(1, npull2, 'single') * uniqid(wpull(ipull))]];
        end
        olist = [olist, lillist(:, 2:end)];
    end
    olist = olist(:, 2:end);

    % Memory managed by MATLAB, so we don't need to free anything.
    % Left in but commented for clarity.
    % bigresx = [];
    % resx = [];

    if verbose
        disp('track.m: Preparing result array...');
    end
    nolist = size(olist, 2);
    res = ones(dd + 1, nolist, 'single');
    for j = 1:dd
        res(j, :) = xyzs(j, olist(1, :));
    end
    res(dd + 1, :) = olist(2, :);

    ndat = size(res, 1);
    u = uniq(res(ndat, :));
    ntracks = numel(u);
    u = [0, u];
    for i = 2:ntracks + 1
        res(ndat, u(i - 1) + 1:u(i)) = i - 1;
    end
end

function [rowtot, coltot, which1] = ...
    trackInner(m, n, xyi, pos, scube, spos, nblocks, strt, fnsh, isort, maxdisq)
    coltot = zeros(m, 1, 'int16');
    rowtot = zeros(n, 1, 'int16');
    which1 = ones(n, 1, 'int16');
    for j = 1:n
        s = mod(scube + spos(j) - 1, nblocks) + 1;
        w = find(strt(s) ~= 0);
        ngood = numel(w);
        if ngood ~= 0
            s = s(w);

            maplen = sum(fnsh(s) - strt(s) + 1);
            map(1:maplen) = 0;
            currentPos = 1;
            for k = 1:ngood
                range = strt(s(k)):fnsh(s(k));
                rangeLength = length(range);
                map(currentPos:currentPos + rangeLength - 1) = isort(range);
                currentPos = currentPos + rangeLength;
            end
            mapidx = map(1:currentPos - 1);

            diffs = xyi(:, mapidx) - pos(:, j);
            distq = sum(diffs.^2, 1)';

            ltmax = distq < maxdisq;
            rowtot(j) = sum(ltmax);

            if rowtot(j) >= 1
                w = find(ltmax);
                coltot(mapidx(w)) = coltot(mapidx(w)) + 1;
                which1(j) = mapidx(w(1));
            end
        end
    end
end
