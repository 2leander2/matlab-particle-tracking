function testIdlBytscl()
    % TESTIDLBYTSCL  Test the IDLBYTSCL function.
    %
    %   TESTIDLBYTSCL() Tests the IDLBYTSCL function against the native
    %   implementation in IDL.

    dbstop if error;
    addpath(genpath('../functions'));

    for i = 1:100
        % Note: Everything other than double needs to check with tolerance
        fprintf('testIdlBytscl.m: Iteration: %d\n', i);
        fprintf('testIdlBytscl.m: Testing uint8 bytscl...\n');
        testUint8Bytscl();
        fprintf('testIdlBytscl.m: Testing uint16 bytscl...\n');
        testUint16Bytscl();
        fprintf('testIdlBytscl.m: Testing single bytscl...\n');
        testSingleBytscl();
        fprintf('testIdlBytscl.m: Testing double bytscl...\n');
        testDoubleBytscl();
    end
    disp("testBytscl.m: All tests passed.");
end

function testUint8Bytscl()
    imageRaw = uint8(rand(200, 200, 100) * 255);
    imageBytscl = idlBytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", "idl", "../functions/idl/idlCall.pro", false, imageRaw);

    assert3dImagesEqual(imageBytscl, imageBytsclIdl, "bytscl uint8", 0.1, 10, false);
    disp("testUint8Bytscl: Test passed.");
end

function testUint16Bytscl()
    imageRaw = uint16(rand(200, 200, 100) * 255);
    imageBytscl = idlBytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", "idl", "../functions/idl/idlCall.pro", false, imageRaw);

    assert3dImagesEqual(imageBytscl, imageBytsclIdl, "bytscl uint16", 0.1, 10, false);
    disp("testUint8Bytscl: Test passed.");
end

function testSingleBytscl()
    imageRaw = rand(200, 200, 100, 'single');
    imageBytscl = idlBytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", "idl", "../functions/idl/idlCall.pro", false, imageRaw);

    assert3dImagesEqual(imageBytscl, imageBytsclIdl, "bytscl single", 0.1, 10, false);
    disp("testSingleBytscl: Test passed.");
end

function testDoubleBytscl()
    imageRaw = rand(200, 200, 100, 'double');
    imageBytscl = idlBytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", "idl", "../functions/idl/idlCall.pro", false, imageRaw);

    assert(isequal(imageBytscl, imageBytsclIdl));
    disp("testDoubleBytscl: Test passed.");
end
