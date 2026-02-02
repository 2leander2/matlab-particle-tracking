function testMsd()
    dbstop if error;
    addpath(genpath('../functions'));

    disp('testMsd.m: Testing msd (msd_kevin.pro parity)');

    % Build a deterministic 2D track array with extra "feature" rows.
    % Layout matches IDL: rows are variables, columns are observations.
    dim = 2;
    numExtraRows = 3;
    timeRow = dim + numExtraRows + 1;
    idRow = dim + numExtraRows + 2;

    ids = [1, 2];
    times = 0:4;

    numCols = numel(ids) * numel(times);
    tarray = zeros(idRow, numCols, 'double');

    col = 1;
    for id = ids
        for t = times
            if id == 1
                x = t;
                y = 0;
            else
                x = 0;
                y = t;
            end

            tarray(1, col) = x;
            tarray(2, col) = y;
            tarray(3:3 + numExtraRows - 1, col) = 0; % placeholders
            tarray(timeRow, col) = t;
            tarray(idRow, col) = id;
            col = col + 1;
        end
    end

    micperpix = [1, 1];
    timestep = 1.0;

    % Note: each idlCall may take up to ~60s.

    % Case 1: defaults (logstep not set)
    disp('testMsd.m: Case 1/3 (default dt sampling)');
    msdMatlab = msd(tarray, 'tw', 0, 'dim', dim, 'timestep', timestep, 'micperpix', micperpix);
    msdIdl = idlCall("msd_kevin($1, tw=$2, dim=$3, timestep=$4, micperpix=$5)", ...
                     false, false, tarray, int32(0), int32(dim), double(timestep), double(micperpix));
    if ~isequal(msdMatlab, msdIdl)
        reportMismatch(msdMatlab, msdIdl, 'Default-mode mismatch vs IDL');
    end
    assert(isequal(msdMatlab, msdIdl), 'testMsd.m: Default-mode mismatch vs IDL');

    % Case 2: logstep enabled
    disp('testMsd.m: Case 2/3 (logstep dt sampling)');
    msdMatlab = msd(tarray, 'tw', 0, 'dim', dim, 'logstep', 1, 'timestep', timestep, 'micperpix', micperpix);
    msdIdl = idlCall("msd_kevin($1, tw=$2, dim=$3, logstep=$4, timestep=$5, micperpix=$6)", ...
                     false, false, tarray, int32(0), int32(dim), int32(1), double(timestep), double(micperpix));
    if ~isequal(msdMatlab, msdIdl)
        reportMismatch(msdMatlab, msdIdl, 'Logstep-mode mismatch vs IDL');
    end
    assert(isequal(msdMatlab, msdIdl), 'testMsd.m: Logstep-mode mismatch vs IDL');

    % Case 3: waiting time shift
    disp('testMsd.m: Case 3/3 (tw waiting time shift)');
    tw = 1;
    msdMatlab = msd(tarray, 'tw', tw, 'dim', dim, 'timestep', timestep, 'micperpix', micperpix);
    msdIdl = idlCall("msd_kevin($1, tw=$2, dim=$3, timestep=$4, micperpix=$5)", ...
                     false, false, tarray, int32(tw), int32(dim), double(timestep), double(micperpix));
    if ~isequal(msdMatlab, msdIdl)
        reportMismatch(msdMatlab, msdIdl, 'tw-shift mismatch vs IDL');
    end
    assert(isequal(msdMatlab, msdIdl), 'testMsd.m: tw-shift mismatch vs IDL');

    disp('testMsd.m: All tests passed.');
end

function reportMismatch(actual, expected, label)
    fprintf(2, 'testMsd.m: %s\n', label);
    fprintf(2, '  size(actual)   = [%s]\n', num2str(size(actual)));
    fprintf(2, '  size(expected) = [%s]\n', num2str(size(expected)));

    if isequal(size(actual), size(expected))
        dif = actual - expected;
        [maxAbs, linIdx] = max(abs(dif(:)));
        [r, c] = ind2sub(size(dif), linIdx);
        fprintf(2, '  max abs diff = %.17g at (row=%d, col=%d)\n', maxAbs, r, c);
        fprintf(2, '  actual(row,col)   = %.17g\n', actual(r, c));
        fprintf(2, '  expected(row,col) = %.17g\n', expected(r, c));
    end
end
