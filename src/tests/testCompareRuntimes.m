function testCompareRuntimes()
    % TESTCOMPARERUNTIMES  Test the runtime of the tracking algorithm in MATLAB and IDL
    %
    %   TESTCOMPARERUNTIMES() Tests the runtime of the tracking algorithm in MATLAB
    %   and IDL and compares the results.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/read_test.tif';

    imageRaw = readVteyeTiff(tiffStackRaw);
    lnoise = 50;
    lobject = 19;

    runtime = measureTrackingRuntime(imageRaw, lnoise, lobject);
    runtimeIdl = idlCall("measureTrackingRuntime($1, $2, $3)", "idl", "../functions/idl/idlCall.pro", imageRaw, lnoise, lobject);

    disp("MATLAB runtime: " + runtime + " seconds");
    disp("IDL runtime: " + runtimeIdl + " seconds");
end