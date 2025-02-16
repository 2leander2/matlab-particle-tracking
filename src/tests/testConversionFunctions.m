function testConversionFunctions()
    dbstop if error;
    addpath(genpath('../functions'));

    for i = 1:100
        fprintf('testConversionFunctions.m: Iteration: %d\n', i);
        fprintf('testConversionFunctions.m: Testing floating to byte conversion...\n');
        testFloatingToByte();
        fprintf('testConversionFunctions.m: Testing long to byte conversion...\n');
        testLongToByte();
        fprintf('testConversionFunctions.m: Testing byte to double conversion...\n');
        testByteToDouble();
    end
    
    disp("testConversionFunctions.m: All tests passed");
end

function testFloatingToByte()
    input = rand(200, 200, 200) * 300;
    result = idlByte(input);
    resultIdl = idlCall( ...
        "byte($1)", ...
        "idl", "../functions/idl/idlCall.pro", ...
        input ...
    );
    assert(isequal(result, resultIdl), 'testFloatingToByte: Test failed');
    disp("testFloatingToByte: Test passed");
end

function testLongToByte()
    input = int64(rand(200, 200, 200) * 300);
    result = idlByte(input);
    resultIdl = idlCall( ...
        "byte($1)", ...
        "idl", "../functions/idl/idlCall.pro", ...
        input ...
    );
    assert(isequal(result, resultIdl), 'testLongToByte: Test failed');
    disp("testLongToByte: Test passed");
end

function testByteToDouble()
    input = uint8(rand(200, 200, 200) * 255);
    result = double(input);
    resultIdl = idlCall( ...
        "double($1)", ...
        "idl", "../functions/idl/idlCall.pro", ...
        input ...
    );
    assert(isequal(result, resultIdl), 'testByteToDouble: Test failed');
    disp("testByteToDouble: Test passed");
end