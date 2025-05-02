function testCompareRuntimes()
    % TESTCOMPARERUNTIMES  Test the runtime of the tracking algorithm in MATLAB and IDL
    %
    %   TESTCOMPARERUNTIMES() Tests the runtime of the tracking algorithm in MATLAB
    %   and IDL, running 10 iterations and comparing the average runtimes.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/test_tiff_stacks/read_test.tif';

    imageRaw = readVteyeTiff(tiffStackRaw);
    lobject = [1, 1, 1];
    lnoise = [15, 15, 9];
    diameter = [15, 15, 9];
    separation = [5, 5, 2];
    threshold = 0.5;

    numIterations = 10;

    matlabRuntimes = zeros(1, numIterations);
    idlRuntimes = zeros(1, numIterations);

    for i = 1:numIterations
        matlabRuntimes(i) = measureTrackingRuntime(imageRaw, lnoise, lobject, ...
                                                   diameter, separation, threshold);

        idlRuntimes(i) = idlCall( ...
                                 "measureTrackingRuntime($1, $2, $3, $4, $5, $6)", ...
                                 "idl", "../functions/idl/idlCall.pro", false, ...
                                 imageRaw, lnoise, lobject, diameter, separation, threshold);
    end

    avgMatlabRuntime = mean(matlabRuntimes);
    avgIdlRuntime = mean(idlRuntimes);

    disp("MATLAB average runtime: " + avgMatlabRuntime + " seconds");
    disp("IDL average runtime: " + avgIdlRuntime + " seconds");
end
