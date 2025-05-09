function testTrack()
    dbstop if error;
    addpath(genpath('../functions'));

    % TODO: implement catptdata and ept3d to generate the test data
    % For now, we will load it from a file.

    % Pre track features are from IDL, so 0-indexed
    featuresIdl = importdata('../../data/cached_features/pre_track.txt')';
    % Convert to exact binary representation such that adding 1.0 does not change the value.
    denominator = 64;
    featuresIdl = round(featuresIdl * denominator) / denominator;
    % Convert positions and time to 1-indexed for MATLAB
    features = featuresIdl;
    features(1:3, :) = features(1:3, :) + 1;
    features(8, :) = features(8, :) + 1;

    maxdisp = single(0.6);
    goodenough = int16(10);
    memory = int16(5);
    dim = 3;

    disp('testTrack.m: Running track');
    result = track(features, maxdisp, 'goodenough', goodenough, 'memory', memory, 'dim', dim);
    resultIdl = idlCall("track($1, $2, goodenough = $3, memory = $4, dim = $5)", ...
                        true, false, featuresIdl, maxdisp, goodenough, memory, dim);

    withoutIndexCorrection = isequal(result, resultIdl);
    withIndexCorrection = isequal(result - 1, resultIdl);
    assert(withoutIndexCorrection || withIndexCorrection, 'testTrack.m: Test failed!');

    disp('testTrack.m: Test passed');
end
