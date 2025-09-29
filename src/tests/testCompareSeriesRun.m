function testCompareSeriesRun()
    dbstop if error;
    addpath(genpath('../functions'));

    experimentDir = '../../dummy_experiment';

    wildcard = 'timeseries_fewsteps_t*.tif';

    imageFilesWildcard = [relToAbsPath(experimentDir), '/images/', wildcard];

    featuresDir = [relToAbsPath(experimentDir), '/features'];
    [~, ~, ~] = mkdir(experimentDir); % Omit "already exists" warning

    lnoise = [1, 1, 1];
    lobject = [9.5, 9.5, 8];
    diameter = [19, 19, 16];
    separation = [9.5, 9.5, 8];

    rmin = 0.0;
    rmax = 10.0;
    deltar = 0.1;

    subset = [1, 2];

    pta = ept3d(imageFilesWildcard, featuresDir, ...
                "lnoise", lnoise, "lobject", lobject, ...
                "diameter", diameter, "separation", separation, ...
                "subset", subset);
    
    idlCall(sprintf('ept3d, ''%s'', ''%s'', bplo=$1, bphi=$2, dia=$3, sep=$4, /tiff', ...
                    imageFilesWildcard, featuresDir), ...
            true, false, lnoise, lobject, diameter, separation);

    ptaIdl = idlCall(sprintf('catptdata(''%s'')', featuresDir), true, false);

    ptc = prepareData(pta);
    ptcIdl = prepareData(ptaIdl);

    figure;
    gr3d(ptc, "rmin", rmin, "rmax", rmax, "deltar", deltar);
    figure;
    gr3d(ptcIdl, "rmin", rmin, "rmax", rmax, "deltar", deltar);
end

function ptc = prepareData(pta)
    d = 5;
    [x1, x2] = bounds(pta(1, :));
    [y1, y2] = bounds(pta(2, :));
    [z1, z2] = bounds(pta(3, :));
    ptb = eclip(pta, [[1, x1 + d, x2 - d]; ...
                      [2, y1 + d, y2 - d]; [3, z1 + d, z2 - d]]);
    figure;
    plotHist(ptb(2, :), "binsize", 1);
    figure;
    plot(ptb(3, :), ptb(4, :), '*');
    ptc = eclip(ptb, [[4, 150000, 400000]; [5, 26, 44]]);
    figure;
    plot(ptc(3, :), ptc(4, :), '*');
    ptc(1, :) = ptc(1, :) .* 0.165;
    ptc(2, :) = ptc(2, :) .* 0.165;
    ptc(3, :) = ptc(3, :) .* 0.200;
end
