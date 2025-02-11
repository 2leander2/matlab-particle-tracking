function testConversionFunctions()
    dbstop if error;
    addpath(genpath('../functions'));

    testFloatingToByte();
    
    disp("testConversionFunctions.m: All tests passed");
end

function testFloatingToByte()
    input = [257, -5, 128.7];
    result = idlByte(singleToByteTest);
    resultIdl = idlCall( ...
        "feature3d($1)", ...
        "idl", "../functions/idl/idlCall.pro", ...
        input ...
    );
    assert(isequal(result, resultIdl), 'testFloatingToByte: Test failed');
    disp("testFloatingToByte: Test passed");
end