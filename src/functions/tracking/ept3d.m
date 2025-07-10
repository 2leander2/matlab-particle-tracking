function ept3d(fname, varargin)
    if isempty(varargin)
        warning('ept3d.m: Default parameters are somewhat arbitrary.');
    end

    p = inputParser;
    addParameter(p, 'bplo', [1, 1, 1]);
    addParameter(p, 'bphi', [5, 5, 5]);
    addParameter(p, 'dia', [11, 11, 11]);
    addParameter(p, 'sep', floor([11, 11, 11] ./ 2));
    addParameter(p, 'filetype', "gdf");
    addParameter(p, 'invert', false);
    addParameter(p, 'debug', false);
    addParameter(p, 'nofix', false);
    addParameter(p, 'pad', false);
    parse(p, varargin{:});
    bplo = p.Results.bplo;
    bphi = p.Results.bphi;
    dia = p.Results.dia;
    sep = p.Results.sep;
    filetype = p.Results.filetype;
    invert = p.Results.invert;
    debug = p.Results.debug;
    nofix = p.Results.nofix;
    pad = p.Results.pad;

    if filetype ~= "gdf" && filetype ~= "tif"
        error('ept3d.m: File type must be gdf or tif');
    end

    fprintf('ept3d.m: Separation = %s\n', num2str(sep));

    f = dir(fname);
    if isempty(f)
        error('ept3d.m: No files found');
    end
    nf = length(f);

    parts = strsplit(f(1).folder, filesep);
    folderName = parts{end};
    previousDir = pwd;
    cd(f(1).folder);
    cd(fullfile('..', '..'));
    featuresFolder = fullfile('features', folderName);
    featuresFolder = relToAbsPath(featuresFolder);
    if ~exist(featuresFolder, 'dir')
        mkdir(featuresFolder);
    end
    cd(previousDir);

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
        if f(i).isdir
            warning('ept3d.m: File %s is a directory, skipping', f(i).name);
            send(dq, []);
            continue
        end
        if ~contains(f(i).name, filetype)
            warning('ept3d.m: File %s is not a %s file, skipping', f(i).name, filetype);
            send(dq, []);
            continue
        end
        fnamei = fullfile(f(i).folder, f(i).name);
        [~, filenameWithoutExt, ~] = fileparts(f(i).name);
        featuresMatFile = fullfile(featuresFolder, ...
                                   [filenameWithoutExt, '.mat']);
        if exist(featuresMatFile, 'file')
            fprintf('ept3d.m: File %s already exists, skipping\n', featuresMatFile);
            send(dq, []);
            continue
        end
        % fprintf('ept3d.m: Loading file %s (%d total)\n', f(i).name, nf);
        switch filetype
            case "gdf"
                % TODO: Implement GDF file reading
                error('ept3d.m: GDF file reading not implemented');
            case "tif"
                a3 = readVteyeTiff(fnamei);
                if isempty(a3)
                    error('ept3d.m: No images found in %s', fnamei);
                end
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
        % Implement debug writing here:
        % if (keyword_set(debug)) then write_gdf,aa,'fig.debug'

        b = bpass3d(aa, bplo, bphi);

        % fprintf("ept3d.m: feature3d: %s\n", f(i).name);
        features = feature3d(b, dia, ...
                             "separation", sep, "threshold", single(0.25));
        parsave(featuresMatFile, features);

        % Update progress bar
        send(dq, []);
    end
    close(h);
end

function parsave(fname, data)
    save(fname, 'data');
end
