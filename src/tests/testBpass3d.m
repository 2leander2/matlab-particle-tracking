function testBpass3d()
    % TESTBPASS3DIDL  Test bpass3d function against IDL implementation
    %
    %   TESTBPASS3DIDL() Tests the bpass3d function with different parameters
    %   and compares the results with the IDL implementation.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = '../../data/tiff_stacks/001_T0.tif';

    imageRaw = readVteyeTiff(tiffStackRaw);

    fprintf("testBpass3d.m: Testing with parameters [2, 1, 1], [15, 15, 9]\n");
    testParameters(imageRaw, [2, 1, 1], [15, 15, 9], 0.02);

    fprintf("testBpass3d.m: Testing with parameters [1, 1, 1], [17, 17, 17]\n");
    testParameters(imageRaw, [1, 1, 1], [17, 17, 17], 0.02);

    fprintf("testBpass3d.m: Testing with parameters [2, 2, 2], [70, 7, 1]\n");
    testParameters(imageRaw, [2, 2, 2], [70, 7, 1], 0.02);

    % TODO fix bytscl
    % fprintf("testBpass3d.m: Testing with parameters 50, 15\n");
    % testParameters(imageRaw, 50, 15, 0);

    fprintf("testBpass3d.m: All tests passed\n");
end

function testParameters(imageRaw, lnoise, lobject, hybridTolerance)
    imageBpassed = bpass3d(imageRaw, lnoise, lobject);
    imageBpassedIdl = idlCall("bpass3d($1, $2, $3)", false, false, imageRaw, lnoise, lobject);

    [equalWithinTol, maxHybridError, ~] = ...
      compareVolumesWithTolerance(imageBpassed, imageBpassedIdl, hybridTolerance, true);
    assert(equalWithinTol, ...
           'testBpass3d.m: Assert failed. Max hybrid error: %f%%\n', ...
           maxHybridError * 100);
    fprintf('testBpass3d.m: Test passed\n');
end
