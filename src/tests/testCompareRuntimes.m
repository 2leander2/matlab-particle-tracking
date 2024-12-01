function testCompareRuntimes()
    % TESTCOMPARERUNTIMES  Test the runtime of the tracking algorithm in MATLAB and IDL
    %
    %   TESTCOMPARERUNTIMES() Tests the runtime of the tracking algorithm in MATLAB
    %   and IDL and compares the results.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/read_test.tif';

    imageRaw = readVteyeTiff(tiffStackRaw);
    lobject = [1, 1, 1];
    lnoise = [15, 15, 9];
    diameter = [15, 15, 9];
    separation = [5, 5, 2];
    threshold = 0.5;

    runtime = measureTrackingRuntime(imageRaw, lnoise, lobject, diameter, separation, threshold);
    runtimeIdl = idlCall("measureTrackingRuntime($1, $2, $3, $4, $5, $6)", "idl", "../functions/idl/idlCall.pro", imageRaw, lnoise, lobject, diameter, separation, threshold);

    disp("MATLAB runtime: " + runtime + " seconds");
    disp("IDL runtime: " + runtimeIdl + " seconds");
end