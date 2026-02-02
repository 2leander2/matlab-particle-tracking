function outmsd = msd(tarray, varargin)
    % MSD  Time-dependent mean squared displacement from t=0 (no time averaging).
    %
    %   outmsd = MSD(tarray) computes the MSD using the same algorithm as
    %   idl_routines/msd_kevin.pro.
    %
    %   outmsd = MSD(tarray, 'tw', tw, 'dim', dim, 'logstep', logstep,
    %                'timestep', timestep, 'micperpix', micperpix,
    %                'outfile', outfile)
    %
    %   Inputs:
    %       tarray    - Track output array (IDL layout): rows are variables,
    %                   columns are observations. Time is in row end-1 and
    %                   particle ID is in row end.
    %
    %   Name-value pairs:
    %       tw        - Waiting time (frame number). Default: 0.
    %       dim       - Spatial dimensionality (2 or 3). Default: 2.
    %       logstep   - If nonzero, uses logarithmic dt sampling. Default: [].
    %       timestep  - Seconds between frames. Default: 1.0.
    %       micperpix - Per-dimension scaling applied to coordinates.
    %                   Default: [0.105, 0.1059].
    %       outfile   - Unused in MATLAB port (IDL writes GDF). Default: [].
    %
    %   Outputs:
    %       outmsd - (2*dim+3) x ndt array:
    %                row 1:           t
    %                rows 2..dim+1:   <dx_i>
    %                rows dim+2..2*dim+1: <dx_i^2> (drift-corrected; see code)
    %                row 2*dim+2:     sum_i <dx_i^2> (drift-corrected)
    %                row 2*dim+3:     N

    p = inputParser;
    addParameter(p, 'tw', []);
    addParameter(p, 'dim', []);
    addParameter(p, 'logstep', []);
    addParameter(p, 'timestep', []);
    addParameter(p, 'micperpix', []);
    addParameter(p, 'outfile', []);
    parse(p, varargin{:});

    tw = p.Results.tw;
    dim = p.Results.dim;
    logstep = p.Results.logstep;
    timestep = p.Results.timestep;
    micperpix = p.Results.micperpix;
    outfile = p.Results.outfile;

    if isempty(timestep)
        timestep = 1.0;
    end
    if isempty(micperpix)
        micperpix = [0.105, 0.1059];
    end
    if isempty(dim)
        dim = 2;
    end
    if isempty(tw)
        tw = 0;
    end

    if ~isempty(outfile)
        error(['msd.m: ''outfile'' is not supported in the MATLAB port. ', ...
               'IDL writes via write_gdf; no MATLAB equivalent is present.']);
    end

    dim = double(dim);
    tw = double(tw);

    ncol = size(tarray, 1);
    if ncol < dim + 2
        error('msd.m: Input array has too few rows for dim=%d.', dim);
    end

    timeRow = ncol - 1;
    idRow = ncol;

    tarr = subsetLocal(tarray, tw);
    maxt = int32(max(tarr(timeRow, :)));

    if numel(micperpix) < dim
        error('msd.m: micperpix must have at least dim=%d elements.', dim);
    end

    % Convert coordinates
    for i = 1:dim
        tarr(i, :) = tarr(i, :) .* micperpix(i);
    end

    % Trim to [coords; time; id]
    all = [tarr(1:dim, :); tarr(timeRow:idRow, :)];
    ncol = dim + 2;
    timeRow = ncol - 1;
    idRow = ncol;

    useLogstep = ~isempty(logstep) && any(logstep ~= 0);

    if ~useLogstep
        dt = 1:double(maxt);
        outmsd = zeros(2 * dim + 3, double(maxt));
        ndt = double(maxt);
    else
        dt = double(idlRound(1.15.^(0:99)));
        dt = dt(uniq(dt));
        dt = reshape(dt, 1, []);
        dt = dt(dt <= double(maxt));
        ndt = numel(dt);
        outmsd = zeros(2 * dim + 3, ndt);
    end

    for i = 1:ndt
        j = dt(i);

        mask = (all(timeRow, :) == 0) | (all(timeRow, :) == j);
        keepers = all(:, mask);

        % IDL SORT uses qsort-like behavior and is not guaranteed stable.
        % msd_kevin relies on a particular ordering within equal-ID groups
        % due to the cyclic SHIFT pairing. Empirically (via idlCall parity
        % test), ties behave like a reverse of original order here.
        ids = keepers(idRow, :);
        ord = (1:numel(ids))';
        [~, sortIdx] = sortrows([ids(:), -ord], [1, 2]);
        sortIdx = sortIdx';
        keepers = keepers(:, sortIdx);

        diffs = keepers - circshift(keepers, [0, 1]);
        w = find((diffs(timeRow, :) == j) & (diffs(idRow, :) == 0));

        if isempty(w)
            deltaxy = single(zeros(dim, 1));
        else
            deltaxy = diffs(1:dim, w);
            if size(deltaxy, 2) <= 1
                deltaxy = reshape(deltaxy, dim, 1);
            end
        end

        totalxy = sum(deltaxy, 2);
        deltaxysq = deltaxy.^2;
        if size(deltaxysq, 2) <= 1
            deltaxysq = reshape(deltaxysq, dim, 1);
        end

        totalxysq = sum(deltaxysq, 2);
        deltar = sum(deltaxysq, 1);
        N = numel(deltar);

        outmsd(1, i) = j;
        outmsd(2:dim + 1, i) = double(totalxy) ./ double(N);
        outmsd(dim + 2:2 * dim + 1, i) = double(totalxysq) ./ double(N);
        outmsd(2 * dim + 2, i) = double(sum(deltar)) ./ double(N);
        outmsd(2 * dim + 3, i) = double(N);
    end

    outmsd(1, :) = outmsd(1, :) .* double(timestep);

    % Drift correction (kept 1:1 with msd_kevin.pro)
    for i = 1:dim
        outmsd(dim + i + 1, :) = outmsd(dim + 2, :) - outmsd(i + 1, :).^2;
    end
    outmsd(2 * dim + 2, :) = sum(outmsd(dim + 2:2 * dim + 1, :), 1);
end

function out = subsetLocal(arrayin, tw)
    ncol = size(arrayin, 1);
    timeRow = ncol - 1;
    idRow = ncol;

    % Keep data at times >= tw
    maskTime = arrayin(timeRow, :) >= tw;

    % Determine which particle IDs exist at exactly tw
    idsAtTw = arrayin(idRow, arrayin(timeRow, :) == tw);
    idsAtTw = reshape(idsAtTw, 1, []);

    maskId = ismember(arrayin(idRow, :), idsAtTw);

    mask = maskTime & maskId;
    out = arrayin(:, mask);

    % Shift time to start at 0
    out(timeRow, :) = out(timeRow, :) - tw;
end
