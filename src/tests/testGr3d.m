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

    % Adjust features for IDL indexing (x, y, z-coordinates)
    trackedIdl = tracked;
    trackedIdl(1:3, :) = trackedIdl(1:3, :) - 1;

    rmin = single(0.0);
    rmax = single(10.0);
    deltar = single(0.01);
    track = true;

    disp('testGr3d.m: Running gr3d');
    result = gr3d(tracked, "rmin", rmin, "rmax", rmax, "deltar", deltar, "track", track);
    resultIdl = idlCall("gr3d($1, rmin = $2, rmax = $3, deltar = $4, track = $5)", true, true, ...
                        trackedIdl, rmin, rmax, deltar, track);

    assert(isequal(result, resultIdl), 'testGr3d.m: Test failed');
    disp('testPlotHist.m: Test passed');
end
