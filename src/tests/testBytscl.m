function testBytscl()
    dbstop if error;
    addpath(genpath('../functions'));

    numIterations = 10;
    normalizedTolerance = 0.1;
    dataTypesToTest = {'single', 'double'};

    for i = 1:numIterations
        fprintf('testBytscl.m: Iteration: %d\n', i);
        for j = 1:length(dataTypesToTest)
            dataType = dataTypesToTest{j};
            fprintf('testBytscl.m: Testing data type: %s\n', dataType);
            testParameters(dataType, normalizedTolerance, true);
        end
    end
    disp("testBytscl.m: All tests passed.");
end

function testParameters(dataType, normalizedTolerance, showFigure)
    imageRaw = rand(512, 512, 100);
    switch dataType
        case 'single'
            imageRaw = single(imageRaw);
        case 'double'
            imageRaw = double(imageRaw);
        otherwise
            error('testBytscl.m: Unsupported data type: %s', dataType);
    end

    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", false, false, imageRaw);

    [equalWithinTol, maxNormalizedError, ~] = ...
      compareVolumesWithTolerance(imageBytscl, imageBytsclIdl, normalizedTolerance, showFigure);
    assert(equalWithinTol, ...
           'testBytscl.m: Assert failed. Max normalized error: %.2f%%\n', ...
           maxNormalizedError * 100);
    disp('testBytscl.m: Test passed');
end
