function testBpass3d()
    % TESTBPASS3D  Test bpass3d function against IDL implementation.
    %
    %   TESTBPASS3D() tests the bpass3d function with various parameter
    %   combinations and compares the results to the original IDL
    %   implementation for numerical faithfulness. This ensures that the
    %   MATLAB version remains compatible and accurate.
    %
    %   The function loads a sample TIFF stack, applies bpass3d with
    %   different lnoise and lobject parameters, and checks the output
    %   against the IDL reference using a normalized tolerance metric.
    %
    %   Example: testBpass3d();
    %
    %   See also BPASS3D, COMPAREVOLUMESWITHTOLERANCE, IDLCALL,
    %   READVTEYETIFF

    dbstop if error;
    addpath(genpath('../functions'));

    % TODO: add image generation function or use a different image for each
    % parameter set.
    tiffStackRaw = '../../data/debug/images/timeseries_fewsteps/timeseries_fewsteps_t0001.tif';
    imageRaw = readVteyeTiff(tiffStackRaw);
    normalizedTolerance = 0.02;
    showFigure = true;
    numIterations = 1;

    parameters = generateParameters(numIterations);
    for i = 1:numIterations
        fprintf('testBpass3d.m: Testing with parameters: %s, %s\n', ...
                num2str(parameters(i).lnoise), num2str(parameters(i).lobject));
        testParameters(imageRaw, parameters(i).lnoise, parameters(i).lobject, ...
                       normalizedTolerance, showFigure);
    end
    disp("testBpass3d.m: All tests passed");
end

function testParameters(imageRaw, lnoise, lobject, normalizedTolerance, showFigure)
    imageBpassed = bpass3d(imageRaw, lnoise, lobject);
    imageBpassedIdl = idlCall("bpass3d($1, $2, $3)", false, false, imageRaw, lnoise, lobject);

    [equalWithinTol, maxNormalizedError, ~] = ...
      compareVolumesWithTolerance(imageBpassed, imageBpassedIdl, normalizedTolerance, showFigure);
    assert(equalWithinTol, ...
           'testBpass3d.m: Assert failed. Max normalized error: %.2f%%\n', ...
           maxNormalizedError * 100);
    disp('testBpass3d.m: Test passed');
end

function parameters = generateParameters(num)
    parameters = struct('lnoise', [], 'lobject', []);
    for i = 1:num
        lnoise = randi([1, 50], 1, 3) / 2;
        lobject = randi([1, 50], 1, 3) / 2;
        parameters(i) = struct('lnoise', lnoise, 'lobject', lobject);
    end
end
