function testTrack()
    dbstop if error;
    addpath(genpath('../functions'));

    % TODO: implement catptdata and ept3d to generate the test data
    % For now, we will load it from a file.

    % Pre track features are from IDL, so 0-indexed
    featuresIdl = importdata('../../dummy_experiment/pre_track.txt')';
    % Convert to exact binary representation such that adding 1.0 does not change the value.
    denominator = 2^8;
    featuresIdl = round(featuresIdl * denominator) / denominator;
    % Convert positions and time to 1-indexed for MATLAB
    features = featuresIdl;
    features(1:3, :) = features(1:3, :) + 1;
    features(8, :) = features(8, :) + 1;
    mismatch = isequal(features(1:3, :) - 1, featuresIdl(1:3, :)) && ...
               isequal(features(8, :) - 1, featuresIdl(8, :));
    assert(mismatch, 'testTrack.m: Shifting indeces causes an input mismatch!');

    maxdisp = single(0.6);
    goodenough = int16(10);
    memory = int16(5);
    dim = 3;

    disp('testTrack.m: Running track');
    result = track(features, maxdisp, 'goodenough', goodenough, 'memory', memory, 'dim', dim);
    resultPython = linkDf(features', maxdisp, memory);
    resultIdl = idlCall("track($1, $2, goodenough = $3, memory = $4, dim = $5)", ...
                        true, false, featuresIdl, maxdisp, goodenough, memory, dim);

    % Convert back to 0-indexed for IDL
    result(1:3, :) = result(1:3, :) - 1;
    result(8:9, :) = result(8:9, :) - 1;
    
    figure('Name', 'Trajectory Comparison');
    
    % Plot MATLAB results
    subplot(1,3,1);
    hold on;
    uniqueIds = unique(result(9,:));
    for id = uniqueIds
        idx = result(9,:) == id;
        plot3(result(1,idx), result(2,idx), result(3,idx), '-o');
    end
    title('MATLAB');
    xlabel('X'); ylabel('Y'); zlabel('Z');
    rotate3d on;
    axis equal;
    grid on;
    
    % Plot Python results
    subplot(1,3,2);
    hold on;
    uniqueIds = unique(resultPython(9,:));
    for id = uniqueIds
        idx = resultPython(9,:) == id;
        plot3(resultPython(1,idx), resultPython(2,idx), resultPython(3,idx), '-o');
    end
    title('Python');
    xlabel('X'); ylabel('Y'); zlabel('Z');
    rotate3d on;
    axis equal;
    grid on;
    
    % Plot IDL results
    subplot(1,3,3);
    hold on;
    uniqueIds = unique(resultIdl(9,:));
    for id = uniqueIds
        idx = resultIdl(9,:) == id;
        plot3(resultIdl(1,idx), resultIdl(2,idx), resultIdl(3,idx), '-o');
    end
    title('IDL');
    xlabel('X'); ylabel('Y'); zlabel('Z');
    rotate3d on;
    axis equal;
    grid on;
    
    disp('testTrack.m: Visualization complete');
end