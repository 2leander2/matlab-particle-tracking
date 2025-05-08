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
    dd = long(size(xyzs, 1) - 1);
    if isempty(dim)
        dim = min(dd, 2);
    end

    t = xyzs(dd + 1, :)';
    st = diff(t);
    if any(st < 0)
        warning('Times are not monotonically increasing!');
    end

    w = find(st > 0) - 1;
    z = long(numel(w));
    if z == 0
        warning('All data have the same time stamp!');
    end

    z = z + 1;

    if sum(st(w + 1) ~= st(w(1) + 1)) ~= 0
        warning('Times are not evenly gridded!');
    end

    res = int32(uniq(t)) - 1;
    res = res + 1;
    res = [0; res; numel(t)];

    ngood = res(2) - res(1);
    eyes = long(0:ngood - 1)' + res(1);

    if ~isempty(inipos)
        pos = inipos(1:dim, :);
        istart = 0;
        n = numel(pos(1, :));
    else
        pos = xyzs(1:dim, eyes + 1);
        istart = 1;
        n = ngood;
    end

    zspan = 50;
    if n > 200
        zspan = 20;
    end
    if n > 500
        zspan = 10;
    end

    resx = zeros(n, zspan, 'int32') - 1;
    bigresx = zeros(n, z, 'int32') - 1;
    mem = zeros(n, 1, 'int32');
    uniqid = single(0:n - 1);
    maxid = n;
    olist = single([0; 0]);

    if ~isempty(goodenough)
        dumphash = zeros(n, 1, "uint8");
        nvalid = zeros(n, 1, "int16");
    end

    if ~isempty(inipos)
        resx(:, 1) = eyes;
        if ~isempty(goodenough)
            nvalid = nvalid + 1;
        end
    end

    maxdisq = maxdisp^2;
    % verbose is set on top

    notnsqrd = (sqrt(single(n * ngood)) >= 200) && (dim < 7);

    if notnsqrd
        cube = zeros(dim, 3^dim, 'int32');
        for d = 0:dim - 1
            numb = 0;
            for j = 0:(3^d):((3^dim) - 1)
                cube(d + 1, j + 1:j + (3^d)) = numb;
                numb = mod(numb + 1, 3);
            end
        end
        volume = 1;
        for d = 0:dim - 1
            [minn, maxx] = bounds(xyzs(d + 1, w + 1), "all");
            volume = volume * (maxx - minn);
        end
        % TODO extract max to idlMax because of implicit type casting differences.
        blocksize = max(maxdisp, (single(volume) / ...
                                  (single(20) * single(ngood)))^(single(1) / single(dim)));
    end
    % ^^^^ Checked
    % Complete down here
    for i = istart:z - 1
        ispan = mod(i, zspan);

        m = res(i + 2) - res(i + 1);
        eyes = int32(0:m - 1)' + res(i + 1);

        if m > 0
            xyi = xyzs(1:dim, eyes + 1);
            found = zeros(m, 1, 'uint8');

            if notnsqrd
                abi = long(xyi ./ blocksize);
                abpos = long(pos ./ blocksize);
                si = zeros(m, 1, 'int32');
                spos = zeros(n, 1, 'int32');
                dimm = zeros(dim, 1, 'int32');
                coff = int32(1);
                for j = 0:dim - 1
                    [minn, maxx] = bounds([abi(j + 1, :), abpos(j + 1, :)], "all");
                    abi(j + 1, :) = abi(j + 1, :) - minn;
                    abpos(j + 1, :) = abpos(j + 1, :) - minn;
                    dimm(j + 1) = maxx - minn + 1;
                    si = si + abi(j + 1, :)' * coff;
                    spos = spos + abpos(j + 1, :)' * coff;
                    coff = coff * dimm(j + 1);
                end
                nblocks = coff;

                cub = cube;
                deg = find(dimm < 3) - 1;
                if ~isempty(deg)
                    for j = 0:numel(deg) - 1
                        cub = cub(:, cub(deg(j + 1) + 1, :) < dimm(deg(j + 1) + 1));
                    end
                end

                scube = zeros(size(cub, 2), 1, 'int32');
                coff = int32(1);
                for j = 0:dim - 1
                    % Tranpose because of implicit expansion (1)
                    scube = scube + cub(j + 1, :)' .* coff';
                    coff = coff .* dimm(j + 1);
                end

                coff = int32(1);
                for j = 0:dim - 1
                    if dimm(j + 1) >= 3
                        scube = scube - coff'; % See above (1)
                    end
                    coff = coff .* dimm(j + 1);
                end
                scube = mod(scube + nblocks, nblocks);

                isort = long(idlSort(si));

                strt = zeros(nblocks, 1, 'int16') - 1;
                fnsh = zeros(nblocks, 1, 'int16');
                for j = 0:idlFix(m - 1)
                    if strt(si(isort(j + 1) + 1) + 1) == -1
                        strt(si(isort(j + 1) + 1) + 1) = j;
                        fnsh(si(isort(j + 1) + 1) + 1) = j;
                    else
                        fnsh(si(isort(j + 1) + 1) + 1) = j;
                    end
                end

                coltot = zeros(m, 1, 'int16');
                rowtot = zeros(n, 1, 'int16');
                which1 = zeros(n, 1, 'int16');
                for j = 0:n - 1
                    map = idlFix(-1);
                    s = mod(scube + spos(j + 1), nblocks);
                    w = find(strt(s + 1) ~= -1) - 1;
                    ngood = numel(w);
                    if ngood ~= 0
                        s = s(w + 1);
                        for k = 0:ngood - 1
                            map = [map; isort(strt(s(k + 1) + 1) + 1:fnsh(s(k + 1) + 1) + 1)];
                        end
                        map = map(2:end);

                        distq = zeros(numel(map), 1, 'double'); % Double because of implicit casting
                        for d = 0:dim - 1
                            distq = distq + (xyi(d + 1, map + 1) - pos(d + 1, j + 1))'.^2; % (1)
                        end
                        ltmax = distq < maxdisq;
                        rowtot(j + 1) = sum(ltmax);

                        if rowtot(j + 1) >= 1
                            w = find(ltmax) - 1;
                            coltot(map(w + 1) + 1) = coltot(map(w + 1) + 1) + 1;
                            which1(j + 1) = map(w(1) + 1);
                        end
                    end
                end

                res = rowtot;
                return

                ntrk = int16(n - sum(rowtot == 0));
                w = find(rowtot == 1);
                if ~isempty(w)
                    ww = find(coltot(which1(w)) == 1);
                    if ~isempty(ww)
                        ndx = w(ww);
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
            else
                wh = find(pos(1, :) >= 0);
                ntrack = numel(wh);
                if ntrack == 0
                    warning('No valid particles to track!');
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
                    ww = find(coltot(which1(w)) == 1);
                    ndx = w(ww);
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
                bonds = zeros(2, 1, 'int32');
                bondlen = [];
                for j = 1:ydim
                    distq = zeros(1, xdim, 'single');
                    for d = 1:dim
                        distq = distq + (xyi(d, labelx) - pos(d, labely(j))).^2;
                    end
                    w = find(distq < maxdisq);
                    ngood = numel(w);
                    res = xdim;
                    return
                    bonds = [bonds, [w; zeros(1, ngood) + j]];
                    res = bonds;
                    return
                    bondlen = [bondlen, distq(w)];
                end
                numbonds = size(bonds, 2);
                mbonds = bonds;
                if (xdim > ydim) < 4
                    nclust = 1;
                    maxsz = 0;
                    mxsz = xdim;
                    mysz = ydim;
                    bmap = -ones(1, numbonds, 'int32');
                else
                    lista = zeros(1, numbonds, 'int32');
                    listb = zeros(1, numbonds, 'int32');
                    nclust = 0;
                    maxsz = 0;
                    thru = xdim;
                    bmap = reshape(bonds(1, :), 1, []);
                    while thru ~= 0
                        w = find(bonds(2, :) >= 0);
                        lista(1) = bonds(2, w(1));
                        listb(1) = bonds(1, w(1));
                        bonds(:, w(1)) = -(nclust + 1);
                        adda = 1;
                        addb = 1;
                        donea = 0;
                        doneb = 0;
                        while (donea ~= adda) || (doneb ~= addb)
                            if donea ~= adda
                                w2 = find(bonds(2, :) == lista(donea + 1));
                                if ~isempty(w2)
                                    listb(addb + 1:addb + numel(w2)) = bonds(1, w2);
                                    bonds(:, w2) = -(nclust + 1);
                                    addb = addb + numel(w2);
                                end
                                donea = donea + 1;
                            end
                            if doneb ~= addb
                                w2 = find(bonds(1, :) == listb(doneb + 1));
                                if ~isempty(w2)
                                    lista(adda + 1:adda + numel(w2)) = bonds(2, w2);
                                    bonds(:, w2) = -(nclust + 1);
                                    adda = adda + numel(w2);
                                end
                                doneb = doneb + 1;
                            end
                        end
                        xsz = numel(unique(listb(1:doneb)));
                        ysz = numel(unique(lista(1:donea)));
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

                for nc = 0:nclust - 1
                    w = find(bmap == -(nc + 1));
                    bondsSub = mbonds(:, w);
                    lensq = bondlen(w);
                    uold = unique(bondsSub(1, :));
                    nold = numel(uold);
                    unew = unique(bondsSub(2, :));
                    nnew = numel(unew);

                    if nnew > 5
                        rnsteps = 1;
                        for ii = 1:nnew
                            rnsteps = rnsteps * numel(find(bondsSub(2, :) == unew(ii)));
                            if rnsteps > 5e4
                                warning('Warning: difficult combinatorics encountered.');
                            end
                            if rnsteps > 2e5
                                error('Excessive Combinatorics! Try reducing maxdisp.');
                            end
                        end
                    end

                    st = zeros(1, nnew, 'int32');
                    fi = zeros(1, nnew, 'int32');
                    h = zeros(1, numel(w), 'int32');
                    ok = ones(1, nold, 'int32');
                    nlost = max(nnew - nold, 0);

                    for ii = 1:nold
                        h(bondsSub(1, :) == uold(ii)) = ii;
                    end

                    st(1) = 1;
                    fi(nnew) = numel(w);
                    if nnew > 1
                        sb = bondsSub(2, :);
                        sbr = [0, sb(1:end - 1)];
                        sbl = [sb(2:end), 0];
                        st(2:end) = find(sb(2:end) ~= sbr(2:end)) + 1;
                        fi(1:nnew - 1) = find(sb(1:end - 1) ~= sbl(1:end - 1));
                    end

                    checkflag = 0;
                    while checkflag ~= 2
                        pt = st - 1;
                        lost = zeros(1, nnew, 'int32');
                        who = 1;
                        losttot = 0;
                        mndisq = nnew * maxdisq;
                        minbonds = [];
                        while who ~= 0
                            if pt(who) ~= fi(who)
                                w2 = find(ok(h(pt(who) + 1:fi(who))));
                                if ~isempty(w2)
                                    if pt(who) ~= st(who) - 1
                                        ok(h(pt(who))) = 1;
                                    end
                                    pt(who) = pt(who) + w2(1);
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
                        end
                        checkflag = checkflag + 1;
                        if checkflag == 1
                            plost = min(floor(mndisq / maxdisq), nnew - 1);
                            if plost > nlost
                                nlost = plost;
                            else
                                checkflag = 2;
                            end
                        end
                    end
                    resx(labely(bondsSub(2, minbonds)), ispan) = eyes(labelx(bondsSub(1, minbonds)));
                    found(labelx(bondsSub(1, minbonds))) = 1;
                end
            end

            w = find(resx(:, ispan) >= 0);
            if ~isempty(w)
                pos(:, w) = xyzs(1:dim, resx(w, ispan) + 1);
                if ~isempty(goodenough)
                    nvalid(w) = nvalid(w) + 1;
                end
            end

            newguys = find(found == 0);
            nnew = numel(newguys);
            if nnew > 0 && isempty(inipos)
                newarr = -ones(nnew, zspan, 'single');
                resx = [resx; newarr];
                resx(n + 1:n + nnew, ispan) = eyes(newguys);
                pos = [pos, xyzs(1:dim, eyes(newguys) + 1)];
                mem = [mem; zeros(nnew, 1, 'single')];
                uniqid = [uniqid, single(0:nnew - 1) + maxid];
                maxid = maxid + nnew;
                if ~isempty(goodenough)
                    dumphash = [dumphash; zeros(nnew, 1, 'uint8')];
                    nvalid = [nvalid; ones(nnew, 1, 'int16')];
                end
                n = n + nnew;
            end
        end

        w = find(resx(:, ispan) ~= -1);
        if ~isempty(w)
            mem(w) = 0;
        end
        mem = mem + (resx(:, ispan) == -1);

        wlost = find(mem == memory + 1);
        nlost = numel(wlost);
        if nlost > 0
            pos(:, wlost) = -maxdisp;
            if ~isempty(goodenough)
                wdump = find(nvalid(wlost) < goodenough);
                ndump = numel(wdump);
                if ndump > 0
                    dumphash(wlost(wdump)) = 1;
                end
            end
        end

        if ispan == zspan || i == z - 1
            nold = size(bigresx, 1);
            nnew = n - nold;
            if nnew > 0
                newarr = -ones(nnew, z, 'single');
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
                    n = numel(wkeep);
                    dumphash = zeros(n, 1, 'uint8');
                end
            end
            bigresx(:, i - ispan + 1:i + 1) = resx(:, 1:ispan + 1);
            resx = -ones(n, zspan, 'single');

            wpull = find(pos(1, :) == -maxdisp);
            npull = numel(wpull);
            if npull > 0
                lillist = zeros(2, 0, 'single');
                for ipull = 1:npull
                    wpull2 = find(bigresx(wpull(ipull), :) ~= -1);
                    npull2 = numel(wpull2);
                    lillist = [lillist, [bigresx(wpull(ipull), wpull2); ones(1, npull2, 'single') * uniqid(wpull(ipull))]];
                end
                olist = [olist, lillist];
            end
            wkeep = find(pos(1, :) >= 0);
            nkeep = numel(wkeep);
            resx = resx(wkeep, :);
            bigresx = bigresx(wkeep, :);
            pos = pos(:, wkeep);
            mem = mem(wkeep);
            uniqid = uniqid(wkeep);
            dumphash = zeros(nkeep, 1, 'uint8');
            if ~isempty(goodenough)
                nvalid = nvalid(wkeep);
            end
            n = nkeep;
        end
    end
end
