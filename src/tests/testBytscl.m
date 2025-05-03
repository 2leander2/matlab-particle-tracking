function testBytscl()

    dbstop if error;
    addpath(genpath('../functions'));

    for i = 1:100
        % Note: Everything other than double needs to check with tolerance
        fprintf('testBytscl.m: Iteration: %d\n', i);
        fprintf('testBytscl.m: Testing uint8 bytscl...\n');
        testUint8Bytscl();
        fprintf('testBytscl.m: Testing uint16 bytscl...\n');
        testUint16Bytscl();
        fprintf('testBytscl.m: Testing single bytscl...\n');
        testSingleBytscl();
        fprintf('testBytscl.m: Testing double bytscl...\n');
        testDoubleBytscl();
    end
    disp("testBytscl.m: All tests passed.");
end

function testUint8Bytscl()
    imageRaw = uint8(rand(200, 200, 100) * 255);
    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", false, false, imageRaw);

    [equalWithinTol, maxHybridError, ~] = ...
      compareVolumesWithTolerance(imageBytscl, imageBytsclIdl, 0.1, true);
    assert(equalWithinTol, ...
           'testBytscl.m: Assert failed. Max hybrid error: %f%%\n', ...
           maxHybridError * 100);
    disp('testBytscl.m: Test passed\n');
end

function testUint16Bytscl()
    imageRaw = uint16(rand(200, 200, 100) * 255);
    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", false, false, imageRaw);

    [equalWithinTol, maxHybridError, ~] = ...
      compareVolumesWithTolerance(imageBytscl, imageBytsclIdl, 0.1, true);
    assert(equalWithinTol, ...
           'testBytscl.m: Assert failed. Max hybrid error: %f%%\n', ...
           maxHybridError * 100);
    disp('testBytscl.m: Test passed\n');
end

function testSingleBytscl()
    imageRaw = rand(200, 200, 100, 'single');
    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", false, false, imageRaw);

    [equalWithinTol, maxHybridError, ~] = ...
      compareVolumesWithTolerance(imageBytscl, imageBytsclIdl, 0.1, true);
    assert(equalWithinTol, ...
           'testBytscl.m: Assert failed. Max hybrid error: %f%%\n', ...
           maxHybridError * 100);
    disp('testBytscl.m: Test passed\n');
end

function testDoubleBytscl()
    imageRaw = rand(200, 200, 100, 'double');
    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", false, false, imageRaw);

    [equalWithinTol, maxHybridError, ~] = ...
      compareVolumesWithTolerance(imageBytscl, imageBytsclIdl, 0.1, true);
    assert(equalWithinTol, ...
           'testBytscl.m: Assert failed. Max hybrid error: %f%%\n', ...
           maxHybridError * 100);
    disp('testBytscl.m: Test passed\n');
end
