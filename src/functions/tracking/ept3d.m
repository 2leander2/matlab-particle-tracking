function alldata = ept3d(imageFilesWildcard, featuresDir, varargin)
    if isempty(varargin)
        warning('ept3d.m: Default parameters are somewhat arbitrary.');
    end

    p = inputParser;

    addParameter(p, 'lnoise', []);
    addParameter(p, 'lobject', []);
    addParameter(p, 'diameter', []);
    addParameter(p, 'separation', []);

    addParameter(p, 'pad', false);
    addParameter(p, 'subset', []);

    parse(p, varargin{:});

    if isempty(p.Results.lnoise)
        error('ept3d.m: lnoise parameter is required');
    end
    if isempty(p.Results.lobject)
        error('ept3d.m: lobject parameter is required');
    end
    if isempty(p.Results.diameter)
        error('ept3d.m: diameter parameter is required');
    end
    if isempty(p.Results.separation)
        error('ept3d.m: separation parameter is required');
    end

    bplo = p.Results.lnoise;
    bphi = p.Results.lobject;
    dia = p.Results.diameter;
    sep = p.Results.separation;

    pad = p.Results.pad;
    subset = p.Results.subset;

    fprintf('ept3d.m: Separation = %s\n', num2str(sep));

    f = dir(imageFilesWildcard);
    if isempty(f)
        error('ept3d.m: No files found');
    end
    nf = length(f);

    % Initialize progress bar using DataQueue
    dq = parallel.pool.DataQueue;
    h = waitbar(0, 'Processing files...');
    progress = 0;
    afterEach(dq, @(~) updateWaitbar());

    function updateWaitbar()
        progress = progress + 1;
        waitbar(progress / nf, h, sprintf('Processing file %d of %d', progress, nf));
    end

    parfor i = 1:nf
        if ~isempty(subset) && ~ismember(i, subset)
            fprintf('ept3d.m: Skipping file %s (%d not in subset)\n', f(i).name, i);
            send(dq, []);
            continue
        end

        if ~contains(f(i).name, ".tif")
            warning('ept3d.m: File %s is not a %s file, skipping', f(i).name, ".tif");
            send(dq, []);
            continue
        end
        fprintf('ept3d.m: Processing %s\n', f(i).name);
        fnamei = fullfile(f(i).folder, f(i).name);
        [~, filenameWithoutExt, ~] = fileparts(f(i).name);
        featuresMatFile = fullfile(featuresDir, ...
                                   [filenameWithoutExt, '.mat']);
        if exist(featuresMatFile, 'file')
            fprintf('ept3d.m: File %s already exists, skipping\n', featuresMatFile);
            send(dq, []);
            continue
        end
        % fprintf('ept3d.m: Loading file %s (%d total)\n', f(i).name, nf);
        a3 = readVteyeTiff(fnamei);
        if isempty(a3)
            error('ept3d.m: No images found in %s', fnamei);
        end
        if invert
            a3 = 255 - a3;
        end
        [nx, ny, nz] = size(a3);
        % Numerical inaccuracy below on the second total call.
        za = total(total(a3, 1), 1) ./ nx ./ ny;
        nzarr = single(0:nz - 1)';
        fit = linfit(nzarr, za);
        a4 = single(a3);
        for j = 1:nz
            a4(:, :, j) = a4(:, :, j) - (j .* fit(2));
        end
        a3 = 0;

        a5 = unshade2(a4);

        if pad
            % TODO: Test branch
            warning('ept3d.m: This branch is not tested!');
            aa = zeros(nx, ny, nz + 2, "uint8");
            aa(:, :, 1) = a5(:, :, 1);
            aa(:, :, nz + 2) = a5(:, :, nz - 2);
            aa(:, :, 2:nz + 1) = a5;
        else
            aa = a5;
        end

        b = bpass3d(aa, bplo, bphi);

        % fprintf("ept3d.m: feature3d: %s\n", f(i).name);
        features = feature3d(b, dia, ...
                             "separation", sep, "threshold", single(0.25));
        parsave(featuresMatFile, features);

        % Update progress bar
        send(dq, []);
    end
    close(h);

    alldata = catptdata(featuresDir, subset);
end

function parsave(fname, data)
    save(fname, 'data');
end

function alldata = catptdata(featuresDir, subset)
    f = dirSorted(featuresDir);
    f = f(endsWith({f.name}, '.mat'));
    nf = length(f);
    if nf == 0
        error('catptdata.m: No files found');
    end
    flag = false;
    count = int32(0);
    for i = 1:nf
        if ~isempty(subset) && ~ismember(i, subset)
            fprintf('catptdata.m: Skipping file %s (%d not in subset)\n', f(i).name, i);
            continue
        end
        if ~contains(f(i).name, ".mat")
            warning('ept3d.m: File %s is not a %s file, skipping', f(i).name, ".mat");
            continue
        end
        fprintf('catptdata.m: Processing %s\n', f(i).name);
        fnamei = fullfile(f(i).folder, f(i).name);
        featdat = load(fnamei).data;
        if numel(featdat) > 4
            nparticles = numel(featdat(1, :));
            d = zeros(1, nparticles) + i;

            featdat = [featdat; d];
            if ~flag
                flag = true;
                nel = numel(featdat(:, 1));
                num = nparticles * nf * 1.2;
                alldata = zeros(nel, long(num));
            end
            if (count + nparticles) < num - 10
                alldata(:, count + 1:count + nparticles) = featdat;
                count = count + nparticles;
            else
                temp = zeros(nel, nparticles * 10);
                num = num + nparticles * 10;
                alldata = [alldata, temp];
                alldata(:, count + 1:count + nparticles) = featdat;
                count = count + nparticles;
            end
        end
    end
    alldata = alldata(:, 1:count);
end
