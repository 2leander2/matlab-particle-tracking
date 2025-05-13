function testGr3d()
    dbstop if error;
    addpath(genpath('../functions'));

    trackedIdl = importdata('../../data/tracked_particles/track.txt')';
    denominator = 64;
    trackedIdl = round(trackedIdl * denominator) / denominator;
    % Convert positions and time to 1-indexed for MATLAB
    tracked = trackedIdl;
    tracked(1:3, :) = tracked(1:3, :) + 1;
    tracked(8, :) = tracked(8, :) + 1;

    rmin = single(0.0);
    rmax = single(10.0);
    deltar = single(0.01);
    track = true;

    normalizedTolerance = 0.01;

    disp('testGr3d.m: Running gr3d');
    result = gr3d(tracked, "rmin", rmin, "rmax", rmax, "deltar", deltar, "track", track);
    resultIdl = idlCall("ericgr3d($1, rmin = $2, rmax = $3, deltar = $4, track = $5)", ...
                        false, true, ...
                        trackedIdl, rmin, rmax, deltar, track);

    absError = abs(result - resultIdl);
    normalizedError = absError ./ max(abs(resultIdl));
    maxNormalizedError = max(normalizedError(:));
    assert(maxNormalizedError < normalizedTolerance, ...
           'testGr3d.m: Test failed with max normalized error: %.2f%%', maxNormalizedError * 100);
    disp('testPlotHist.m: Test passed');
end
