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

    [~, ia] = unique(flip(t), 'stable');
    res = numel(t) - ia + 1;
    res = sort(res);
    res = res + 1;
    res = [1; res; numel(t)];

    ngood = res(2) - res(1);
    % ^^^ CHECKED
    if ~isempty(inipos)
        pos = inipos(1:dim, :);
        istart = 1;
        n = numel(pos(1, :));
    else
        pos = xyzs(1:dim, bnd(1):bnd(2) - 1);
        istart = 2;
    end
    if isempty(goodenough)
        useGood = false;
    else
        useGood = true;
        nvalid = ones(n, 1, 'single');
    end
    zspan = 50;
    if n > 200
        zspan = 20;
    end
    if n > 500
        zspan = 10;
    end
    resx = -ones(n, zspan, 'single');
    bigresx = -ones(n, numel(t), 'single');
    mem = zeros(n, 1, 'single');
    uniqid = single(0:n - 1);
    maxid = n;
    olist = [];
    if isempty(inipos)
        resx(:, 1) = single(bnd(1):bnd(2) - 1).';
    end
    maxdisq = single(maxdisp^2);
    notnsqrd = (sqrt(single(n * ngood)) >= 200) && (dim < 7);
    for i = istart:numel(bnd) - 1
        ispan = mod(i - istart, zspan) + 1;
        m = bnd(i + 1) - bnd(i);
        if m > 0
            eyes = bnd(i):(bnd(i + 1) - 1);
            xyi = single(xyzs(1:dim, eyes));
            found = zeros(m, 1, 'uint8');
            if notnsqrd
                blocksize = single(maxdisp);
                abi = floor(double(xyi) / double(blocksize));
                abpos = floor(double(pos) / double(blocksize));
                si = zeros(1, m, 'single');
                dimm = ones(1, dim, 'single');
                for d = 1:dim
                    dimm(d) = 3;
                end
                cube = zeros(dim, 3^dim, 'single');
                for d = 1:dim
                    numb = 0;
                    step = 3^(d - 1);
                    for j = 1:3^dim
                        if mod(j - 1, step) == 0
                            cube(d, j:j + step - 1) = single(mod(numb, 3));
                            numb = numb + 1;
                        end
                    end
                end
                scube = mod(1:numel(cube(1, :)), prod(dimm));
                [~, isort] = sort(si);
                strt = -ones(1, prod(dimm), 'single');
                fnsh = zeros(1, prod(dimm), 'single');
                coltot = zeros(m, 1, 'single');
                rowtot = zeros(n, 1, 'single');
                which1 = zeros(n, 1, 'single');
                for j = 1:n
                end
                ntrk = single(n) - sum(rowtot == 0);
                w = find(rowtot == 1);
                if ~isempty(w)
                    for k = 1:numel(w)
                        which1(w(k)) = w(k);
                    end
                end
            else
                dq = zeros(m, n, 'single');
                for d = 1:dim
                    dq = dq + (repmat(double(xyi(d, :)).', 1, n) - ...
                               repmat(double(pos(d, :)), m, 1)).^2;
                end
                ltmax = dq < maxdisq;
                rowtot = single(sum(ltmax, 2));
                coltot = single(sum(ltmax, 1).');
                which1 = zeros(n, 1, 'single');
                for j = 1:n
                    idx = find(ltmax(:, j), 1);
                    if ~isempty(idx)
                        which1(j) = idx;
                    end
                end
                ntrk = single(n) - sum(rowtot == 0);
                w = find(rowtot == 1);
                if ~isempty(w)
                    for k = 1:numel(w)
                        which1(w(k)) = w(k);
                    end
                end
            end
            % Handle non-trivial bonds
            labely = find(rowtot > 0);
            if ~isempty(labely)
                labelx = find(coltot > 0);
                bonds = [];
                bondlen = [];
                for j = 1:numel(labely)
                    distq = zeros(1, numel(labelx), 'single');
                    for d = 1:dim
                        distq = distq + (xyi(d, labelx) - pos(d, labely(j))).^2;
                    end
                    w = find(distq < maxdisq);
                    bonds = [bonds; [labelx(w); ones(1, numel(w)) * labely(j)]];
                    bondlen = [bondlen, distq(w)];
                end

                % Permutation code to find optimal bonds
                if ~isempty(bonds)
                    % Number of old and new particles in the bonds
                    uold = unique(bonds(1, :));
                    unew = unique(bonds(2, :));
                    nold = numel(uold);
                    nnew = numel(unew);

                    % Check combinatorics
                    if nnew > 5
                        rnsteps = 1;
                        for ii = 1:nnew
                            rnsteps = rnsteps * sum(bonds(2, :) == unew(ii));
                            if rnsteps > 5e4
                                warning('Difficult combinatorics encountered.');
                            end
                            if rnsteps > 2e5
                                error('Excessive combinatorics! Try reducing maxdisp.');
                            end
                        end
                    end

                    % Find minimum bond configuration
                    minbonds = [];
                    mndisq = nnew * maxdisq;
                    for perm = perms(1:nnew)
                        dsq = 0;
                        valid = true;
                        for k = 1:nnew
                            idx = find(bonds(2, :) == unew(perm(k)) & bonds(1, :) == uold(k), 1);
                            if isempty(idx)
                                valid = false;
                                break
                            end
                            dsq = dsq + bondlen(idx);
                        end
                        if valid && dsq < mndisq
                            mndisq = dsq;
                            minbonds = perm;
                        end
                    end

                    % Update results with minimum bond configuration
                    for k = 1:nnew
                        idx = find(bonds(2, :) == unew(minbonds(k)) & bonds(1, :) == uold(k), 1);
                        resx(labely(bonds(2, idx)), ispan) = eyes(bonds(1, idx));
                        found(bonds(1, idx)) = 1;
                    end
                end
            end
            w_idx = find(resx(:, ispan) ~= -1);
            if ~isempty(w_idx)
                mem(w_idx) = 0;
            end
            mem = mem + (resx(:, ispan) == -1);
            wlost = find(mem == single(memory + 1));
            if ~isempty(wlost)
                pos(:, wlost) = -single(maxdisp);
            end
            if (ispan == zspan) || (i == numel(bnd) - 1)
                nold = size(bigresx, 1);
                nnew = n - nold;
                if nnew > 0
                    newarr = -ones(nnew, numel(t), 'single');
                    bigresx = [bigresx; newarr];
                end
                if useGood
                    if sum(nvalid) == 0
                    end
                end
                if ~verbose && ~quiet
                    fprintf('%d of %d done. Tracking %d particles, %d tracks total.\n', ...
                            i, numel(t), ntrk, n);
                end
                bigresx(:, i - ispan + 1:i) = resx(:, 1:ispan);
                resx = -ones(n, zspan, 'single');
                wkeep = find(pos(1, :) >= 0);
                if isempty(wkeep)
                    error('No particles');
                end
                resx = resx(wkeep, :);
                bigresx = bigresx(wkeep, :);
                pos = pos(:, wkeep);
                mem = mem(wkeep);
                uniqid = uniqid(wkeep);
                n = numel(wkeep);
            end
        end
        if useGood
            nvalid_sum = sum(bigresx >= 0, 2);
            wkeep = find(nvalid_sum >= goodenough);
            if numel(wkeep) < n
                bigresx = bigresx(wkeep, :);
                n = numel(wkeep);
                uniqid = uniqid(wkeep);
                pos = pos(:, wkeep);
            end
        end
        wpull = find(pos(1, :) ~= -single(2 * maxdisp));
        if ~isempty(wpull)
            olist = [];
            for ipull = 1:numel(wpull)
                wpull2 = find(bigresx(wpull(ipull), :) ~= -1);
                olist = [olist, [uniqid(wpull(ipull)); ...
                                 ones(1, numel(wpull2), 'single') * uniqid(wpull(ipull))]];
            end
        end
        ndat = size(xyzs, 1) - 1;
        u = unique(bigresx(end, :));
        res = bigresx;
        return
        ntracks = numel(u);
        u = [-1, u];
        for i = 2:numel(u)
            inds = (bigresx(end, :) > u(i - 1)) & (bigresx(end, :) <= u(i));
            bigresx(end, inds) = i - 2;
        end
        res = [xyzs(1:dd, olist(1, :)); olist(2, :)];
    end
