function testCompareSeriesRun()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffTimeSeriesDir = ...
        '../../data/debug/images/timeseries_fewsteps';
    tifftimeSeriesFileWildcard = ...
        'timeseries_fewsteps_t*.tif';

    path = [tiffTimeSeriesDir, '/', tifftimeSeriesFileWildcard];
    pathIdl = [relToAbsPath(tiffTimeSeriesDir), '\', ...
               tifftimeSeriesFileWildcard];

    bplo = [1, 1, 1];
    bphi = [9.5, 9.5, 8];
    dia = [19, 19, 16];
    sep = [9.5, 9.5, 8];

    rmin = 0.0;
    rmax = 10.0;
    deltar = 0.1;

    % ept3d(path, "bplo", bplo, "bphi", bphi, "dia", dia, "sep", sep, "filetype", "tif");
    idlCall(sprintf('ept3d, ''%s'', bplo=$1, bphi=$2, dia=$3, sep=$4, /tiff', pathIdl), ...
            true, false, bplo, bphi, dia, sep);

    tiffTimeSeriesDir = ...
        '../../data/experimental/features/dyn_28.10.15';
    tifftimeSeriesFileWildcard = ...
        'dyn_28.10.15_vol001_t*.';
    path = [tiffTimeSeriesDir, '/', tifftimeSeriesFileWildcard, 'mat'];
    pathIdl = [relToAbsPath(tiffTimeSeriesDir), '\', ...
               tifftimeSeriesFileWildcard, 'gdf'];

    pta = catptdata(path);
    ptaIdl = idlCall(sprintf('catptdata(''%s'')', pathIdl), true, false);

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
