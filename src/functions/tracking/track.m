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
    dd = size(xyzs, 1) - 1;
    if isempty(dim)
        dim = min(dd, 2);
    end

    t = xyzs(dd + 1, :)';
    st = diff(t);
    if any(st < 0)
        error('Times are not monotonically increasing');
    end

    w = find(st > 0);
    z = numel(w);
    if all(z == 0)
        error('All data have the same time stamp');
    end

    z = z + 1;

    if sum(st(w) ~= st(w(1))) ~= 0
        error('Time intervals are not constant');
    end

    res = uniq(t);
    res = res + 1;
    res = [1; res; numel(t) + 1];

    ngood = res(2) - res(1);
    eyes = long(0:ngood - 1)' + res(1) - 1;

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

    resx = zeros(n, zspan, 'single') - 1;
    bigresx = zeros(n, z, 'single') - 1;
    mem = zeros(n, 1, 'single');
    uniqid = single(0:n - 1);
    maxid = n;
    olist = [0.0, 0.0];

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

    maxdisq = single(maxdisp^2);
    % verbose is set on top

    notnsqrd = (sqrt(single(n * ngood)) >= 200) && (dim < 7);

    if notnsqrd
        cube = zeros(dim, 3^dim, 'single');
        for d = 0:dim - 1
            numb = 0;
            for j = 0:(3^d):((3^dim) - 1)
                cube(d + 1, j + 1:j + (3^d)) = numb;
                numb = mod(numb + 1, 3);
            end
        end
        volume = 1;
        for d = 0:dim - 1
            [minn, maxx] = bounds(xyzs(d + 1, w), "all");
            volume = volume * (maxx - minn);
        end
        blocksize = max(maxdisp, (single(volume) / (single(20) * ngood))^(single(1) / dim));
    end
    % ^^^^ Checked
    for i = istart:(z - 1)
        ispan = mod(i, zspan);

        m = res(i + 2) - res(i + 1);
        eyes = (0:(m - 1))' + res(i + 1);

        if m > 0
            xyi = xyzs(1:dim, eyes + 1);
            found = zeros(m, 1, 'uint8');

            if notnsqrd
                abi = int64(floor(xyi / blocksize));
                abpos = int64(floor(pos / blocksize));
                si = zeros(m, 1, 'int64');
                spos = zeros(n, 1, 'int64');
                dimm = zeros(dim, 1, 'int64');
                coff = int64(1);
                for j = 1:dim
                    minn = min([abi(j, :), abpos(j, :)]);
                    abi(j, :) = abi(j, :) - minn;
                    abpos(j, :) = abpos(j, :) - minn;
                    dimm(j) = max([abi(j, :), abpos(j, :)]) - minn + 1;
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

                scube = zeros(1, size(cub, 2), 'int64');
                coff = int64(1);
                for j = 1:dim
                    scube = scube + cub(j, :) * coff;
                    coff = coff * dimm(j);
                end

                for j = 1:dim
                    if dimm(j) >= 3
                        scube = scube - coff / dimm(j);
                    end
                    coff = coff * dimm(j);
                end
                scube = mod(scube + nblocks, nblocks);

                [~, isort] = sort(si);
                strt = -ones(nblocks, 1, 'int32');
                fnsh = zeros(nblocks, 1, 'int32');
                for j = 1:m
                    idx = si(isort(j)) + 1;
                    if strt(idx) == -1
                        strt(idx) = j;
                        fnsh(idx) = j;
                    else
                        fnsh(idx) = j;
                    end
                end

                coltot = zeros(m, 1, 'int32');
                rowtot = zeros(n, 1, 'int32');
                which1 = zeros(n, 1, 'int32');
                for j = 1:n
                    map = -1;
                    s = mod(scube + spos(j), nblocks) + 1;
                    w = find(strt(s) ~= -1);
                    if ~isempty(w)
                        s = s(w);
                        map = [];
                        for k = 1:numel(s)
                            map = [map, isort(strt(s(k)):fnsh(s(k)))'];
                        end
                        distq = zeros(numel(map), 1, 'single');
                        for d = 1:dim
                            distq = distq + (xyi(d, map) - pos(d, j)).^2;
                        end
                        ltmax = distq < maxdisq;
                        rowtot(j) = sum(ltmax);
                        if rowtot(j) >= 1
                            w2 = find(ltmax);
                            coltot(map(w2)) = coltot(map(w2)) + 1;
                            which1(j) = map(w2(1));
                        end
                    end
                end

                ntrk = n - sum(rowtot == 0);
                w = find(rowtot == 1);
                if ~isempty(w)
                    ww = find(coltot(which1(w)) == 1);
                    if ~isempty(ww)
                        ndx = w(ww);
                        resx(ndx, ispan + 1) = eyes(which1(ndx)) + 1;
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
                    error('Warning: No valid particles to track!');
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
                rowtot = zeros(n, 1, 'int32');
                rowtot(wh) = sum(ltmax, 1)';
                if ntrack > 1
                    coltot = sum(ltmax, 2);
                else
                    coltot = ltmax;
                end
                which1 = zeros(n, 1, 'int32');
                for j = 1:ntrack
                    [mx, w] = max(ltmax(:, j));
                    which1(wh(j)) = w;
                end
                ntrk = n - sum(rowtot == 0);
                w = find(rowtot == 1);
                if ~isempty(w)
                    ww = find(coltot(which1(w)) == 1);
                    ndx = w(ww);
                    if ~isempty(ndx)
                        resx(ndx, ispan + 1) = eyes(which1(ndx)) + 1;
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
                bonds = zeros(2, 0, 'int64');
                bondlen = zeros(0, 1, 'single');
                for j = 1:ydim
                    distq = zeros(xdim, 1, 'single');
                    for d = 1:dim
                        distq = distq + (xyi(d, labelx) - pos(d, labely(j))).^2;
                    end
                    w = find(distq < maxdisq);
                    ngood = numel(w);
                    if ngood > 0
                        bonds = [bonds, [labelx(w); repmat(j, 1, ngood)]];
                        bondlen = [bondlen; distq(w)];
                    end
                end
                numbonds = size(bonds, 2);
                mbonds = bonds;

                if (xdim > ydim) < 4
                    nclust = 1;
                    maxsz = 0;
                    mxsz = xdim;
                    mysz = ydim;
                    bmap = -ones(numbonds, 1, 'int64');
                else
                    lista = zeros(numbonds, 1, 'int32');
                    listb = zeros(numbonds, 1, 'int32');
                    nclust = 0;
                    maxsz = 0;
                    thru = xdim;
                    bonds_tmp = bonds;
                    while thru ~= 0
                        w = find(bonds_tmp(2, :) >= 0, 1);
                        lista(1) = bonds_tmp(2, w);
                        listb(1) = bonds_tmp(1, w);
                        bonds_tmp(:, w) = -(nclust + 1);
                        adda = 1;
                        addb = 1;
                        donea = 0;
                        doneb = 0;
                        while (donea ~= adda) || (doneb ~= addb)
                            if donea ~= adda
                                w = find(bonds_tmp(2, :) == lista(donea + 1));
                                ngood = numel(w);
                                if ngood > 0
                                    listb(addb + 1:addb + ngood) = bonds_tmp(1, w);
                                    bonds_tmp(:, w) = -(nclust + 1);
                                    addb = addb + ngood;
                                end
                                donea = donea + 1;
                            end
                            if doneb ~= addb
                                w = find(bonds_tmp(1, :) == listb(doneb + 1));
                                ngood = numel(w);
                                if ngood > 0
                                    lista(adda + 1:adda + ngood) = bonds_tmp(2, w);
                                    bonds_tmp(:, w) = -(nclust + 1);
                                    adda = adda + ngood;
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
                    bmap = reshape(bonds(1, :), [], 1);
                end

                for nc = 0:(nclust - 1)
                    w = find(bmap == -(nc + 1));
                    bonds_sub = mbonds(:, w);
                    lensq = bondlen(w);

                    uold = unique(bonds_sub(1, :));
                    nold = numel(uold);
                    unew = unique(bonds_sub(2, :));
                    nnew = numel(unew);

                    if nnew > 5
                        rnsteps = 1;
                        for ii = 1:nnew
                            rnsteps = rnsteps * numel(find(bonds_sub(2, :) == unew(ii)));
                            if rnsteps > 5e4
                                warning('Warning: difficult combinatorics encountered.');
                            end
                            if rnsteps > 2e5
                                error('Excessive Combinatorics! Try reducing maxdisp.');
                            end
                        end
                    end

                    st = zeros(nnew, 1, 'int32');
                    fi = zeros(nnew, 1, 'int32');
                    h = zeros(numel(w), 1, 'int32');
                    ok = ones(nold, 1, 'int32');
                    nlost = max(nnew - nold, 0);

                    for ii = 1:nold
                        h(bonds_sub(1, :) == uold(ii)) = ii;
                    end

                    st(1) = 1;
                    fi(nnew) = numel(w);
                    if nnew > 1
                        sb = bonds_sub(2, :);
                        sbr = circshift(sb, 1);
                        sbl = circshift(sb, -1);
                        st(2:end) = find(sb(2:end) ~= sbr(2:end)) + 1;
                        fi(1:nnew - 1) = find(sb(1:end - 1) ~= sbl(1:end - 1));
                    end

                    checkflag = 0;
                    while checkflag ~= 2
                        pt = st - 1;
                        lost = zeros(nnew, 1, 'int32');
                        who = 1;
                        losttot = 0;
                        mndisq = nnew * maxdisq;
                        minbonds = [];
                        while who ~= 0
                            if pt(who) ~= fi(who)
                                w2 = find(ok(h(pt(who) + 1:fi(who))));
                                ngood = numel(w2);
                                if ngood > 0
                                    if pt(who) ~= st(who) - 1
                                        ok(h(pt(who))) = 1;
                                    end
                                    pt(who) = pt(who) + 1 + w2(1) - 1;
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

                    resx(labely(bonds_sub(2, minbonds)), ispan + 1) = eyes(labelx(bonds_sub(1, minbonds))) + 1;
                    found(labelx(bonds_sub(1, minbonds))) = 1;
                end
            end

            w = find(resx(:, ispan + 1) >= 0);
            nww = numel(w);
            if nww > 0
                pos(:, w) = xyzs(1:dim, resx(w, ispan + 1));
                if ~isempty(goodenough)
                    nvalid(w) = nvalid(w) + 1;
                end
            end

            newguys = find(found == 0);
            nnew = numel(newguys);
            if nnew > 0 && isempty(inipos)
                newarr = -ones(nnew, zspan, 'single');
                resx = [resx; newarr];
                resx(n + 1:n + nnew, ispan + 1) = eyes(newguys) + 1;
                pos = [pos, xyzs(1:dim, eyes(newguys) + 1)];
                mem = [mem; zeros(nnew, 1, 'single')];
                uniqid = [uniqid, (0:(nnew - 1)) + maxid];
                maxid = maxid + nnew;
                if ~isempty(goodenough)
                    dumphash = [dumphash; zeros(nnew, 1, 'uint8')];
                    nvalid = [nvalid; ones(nnew, 1, 'int16')];
                end
                n = n + nnew;
            end
        end

        w = find(resx(:, ispan + 1) ~= -1);
        nok = numel(w);
        if nok ~= 0
            mem(w) = 0;
        end
        mem = mem + (resx(:, ispan + 1) == -1);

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

        if (ispan == zspan - 1) || (i == z - 1)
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
                    lillist = [lillist, [bigresx(wpull(ipull), wpull2); ones(1, npull2) * uniqid(wpull(ipull))]];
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
            n = nkeep;
            dumphash = zeros(n, 1, 'uint8');
            if ~isempty(goodenough)
                nvalid = nvalid(wkeep);
            end
        end
    end
end
