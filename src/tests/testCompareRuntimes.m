function testCompareRuntimes()
    % TESTCOMPARERUNTIMES  Test the runtime of the tracking algorithm in MATLAB and IDL
    %
    %   TESTCOMPARERUNTIMES() Tests the runtime of the tracking algorithm in MATLAB
    %   and IDL, running 10 iterations and comparing the average runtimes.
    % DEPRECATED: This function is deprecated and will be removed in a future commit.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/debug/images/timeseries_fewsteps/timeseries_fewsteps_t0001.tif';
    imageRaw = readVteyeTiff(tiffStackRaw);

    lnoise = [15, 15, 9];
    lobject = [1, 1, 1];
    diameter = [15, 15, 9];
    separation = [5, 5, 2];

    threshold = 0.5;
    numIterations = 10;

    runtimes = zeros(1, numIterations);
    runtimesIdl = zeros(1, numIterations);

    for i = 1:numIterations
        [runtime, runtimeIdl] = ...
          compareRuntimes(imageRaw, lnoise, lobject, diameter, separation, threshold);
        runtimes(i) = runtime;
        runtimesIdl(i) = runtimeIdl;
    end

    avgRuntime = mean(runtimes);
    avgRuntimeIdl = mean(runtimesIdl);

    disp("MATLAB average runtime: " + avgRuntime + " seconds");
    disp("IDL average runtime: " + avgRuntimeIdl + " seconds");
end
