function testTrack()
    dbstop if error;
    addpath(genpath('../functions'));

    % TODO: implement catptdata and ept3d to generate the test data
    % For now, we will load it from a file.

    features = importdata('../../data/cached_features/pre_track.txt')';
    featuresIdl = features;
    featuresIdl(1:3, :) = featuresIdl(1:3, :) - 1;

    fprintf('testTrack.m: Running track\n');
    result = track(features, 1);
    resultIdl = idlCall( ...
                        "track($1, 1)", ...
                        "idl", "../functions/idl/idlCall.pro", false, featuresIdl ...
                       );

    assert(isequal(result, resultIdl), 'testTrack: Test failed');
    fprintf('testTrack.m: Test passed\n');
end
