function testTrack()
    dbstop if error;
    addpath(genpath('../functions'));

    % TODO: implement catptdata and ept3d to generate the test data
    % For now, we will load it from a file.

    % Pre track features are from IDL, so 0-indexed
    features = importdata('../../data/cached_features/pre_track.txt')';
    featuresIdl = features;
    maxdisp = single(0.5);
    % % Convert positions and time to 1-indexed for MATLAB
    % features(1:3, :) = features(1:3, :) + 1;
    % features(8, :) = features(8, :) + 1;
    % % Revert to 0-indexed for IDL
    % featuresIdl = features;
    % featuresIdl(1:3, :) = featuresIdl(1:3, :) - 1;
    % featuresIdl(8, :) = featuresIdl(8, :) - 1;

    disp('testTrack.m: Running track');
    result = track(features, maxdisp);
    resultIdl = idlCall("track($1, $2)", true, false, featuresIdl, maxdisp);

    withoutIndex = isequal(result, resultIdl);
    withIndex = isequal(result - 1, resultIdl);
    assert(withoutIndex || withIndex, 'testTrack.m: Test failed!');

    disp('testTrack.m: Test passed');
end
