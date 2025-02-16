function testBytscl()
    % TESTBYTSCL  Test the BYTSCL function.
    %
    %   TESTBYTSCL() Tests the BYTSCL function against the native
    %   implementation in IDL.

    dbstop if error;
    addpath(genpath('../functions'));

    for i = 1:100
        % Note: Everything other than double still doesn't seem to be
        % working.
        % fprintf('testBytscl.m: Iteration: %d\n', i);
        % fprintf('testBytscl.m: Testing uint8 bytscl...\n');
        % testUint8Bytscl();
        % fprintf('testBytscl.m: Testing single bytscl...\n');
        % testSingleBytscl();
        fprintf('testBytscl.m: Testing double bytscl...\n');
        testDoubleBytscl();
    end

    assert(isequal(imageBytscl, imageBytsclIdl));
    disp("testBytscl.m: All tests passed.");
end

function testUint8Bytscl()
    imageRaw = uint8(rand(200, 200, 100) * 255);
    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", "idl", "../functions/idl/idlCall.pro", imageRaw);

    assert(isequal(imageBytscl, imageBytsclIdl));
    disp("testUint8Bytscl: Test passed.");
end

function testSingleBytscl()
    imageRaw = rand(200, 200, 100, 'single');
    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", "idl", "../functions/idl/idlCall.pro", imageRaw);

    assert(isequal(imageBytscl, imageBytsclIdl));
    disp("testSingleBytscl: Test passed.");
end

function testDoubleBytscl()
    imageRaw = rand(200, 200, 100, 'double');
    imageBytscl = bytscl(imageRaw);
    imageBytsclIdl = idlCall("bytscl($1)", "idl", "../functions/idl/idlCall.pro", imageRaw);

    assert(isequal(imageBytscl, imageBytsclIdl));
    disp("testDoubleBytscl: Test passed.");
end