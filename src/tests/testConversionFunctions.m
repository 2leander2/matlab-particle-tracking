function testConversionFunctions()
    dbstop if error;
    addpath(genpath('../functions'));

    for i = 1:100
        fprintf('testConversionFunctions.m: Iteration: %d\n', i);
        fprintf('testConversionFunctions.m: Testing floating to byte conversion...\n');
        testDoubleToByte();
        fprintf('testConversionFunctions.m: Testing long to byte conversion...\n');
        testLongToByte();
        fprintf('testConversionFunctions.m: Testing byte to double conversion...\n');
        testByteToDouble();
        fprintf('testConversionFunctions.m: Testing single to double conversion...\n');
        testSingleToDouble();
        fprintf('testConversionFunctions.m: Testing double to uint16 conversion...\n');
        testDoubleToUint16();
        fprintf('testConversionFunctions.m: Testing double to int16 conversion...\n');
        testDoubleToInt16();
        fprintf('testConversionFunctions.m: Testing double to int32 conversion...\n');
        testDoubleToInt32();
    end

    disp("testConversionFunctions.m: All tests passed");
end

function testDoubleToByte()
    input = (rand(200, 200, 200, 'double') - 0.5) * 300;
    result = idlByte(input);
    resultIdl = idlCall( ...
                        "byte($1)", ...
                        "idl", "../functions/idl/idlCall.pro", false, ...
                        input ...
                       );
    assert(isequal(result, resultIdl), 'testFloatingToByte: Test failed');
    disp("testFloatingToByte: Test passed");
end

function testLongToByte()
    input = int64((rand(200, 200, 200, 'double') - 0.5) * 300);
    result = idlByte(input);
    resultIdl = idlCall( ...
                        "byte($1)", ...
                        "idl", "../functions/idl/idlCall.pro", false, ...
                        input ...
                       );
    assert(isequal(result, resultIdl), 'testLongToByte: Test failed');
    disp("testLongToByte: Test passed");
end

function testSingleToDouble()
    input = (rand(200, 200, 200, 'single') - 0.5) * 300;
    result = double(input);
    resultIdl = idlCall( ...
                        "double($1)", ...
                        "idl", "../functions/idl/idlCall.pro", false, ...
                        input ...
                       );
    assert(isequal(result, resultIdl), 'testSingleToDouble: Test failed');
    disp("testSingleToDouble: Test passed");
end

function testByteToDouble()
    input = uint8(rand(200, 200, 200) * 255);
    result = double(input);
    resultIdl = idlCall( ...
                        "double($1)", ...
                        "idl", "../functions/idl/idlCall.pro", false, ...
                        input ...
                       );
    assert(isequal(result, resultIdl), 'testByteToDouble: Test failed');
    disp("testByteToDouble: Test passed");
end

function testDoubleToUint16()
    input = (rand(200, 200, 200, 'double') - 0.5) * 300;
    result = idlUint(input);
    resultIdl = idlCall( ...
                        "uint($1)", ...
                        "idl", "../functions/idl/idlCall.pro", false, ...
                        input ...
                       );
    assert(isequal(result, resultIdl), 'testDoubleToUint16: Test failed');
    disp("testDoubleToUint16: Test passed");
end

function testDoubleToInt16()
    input = (rand(200, 200, 200, 'double') - 0.5) * 300;
    result = idlFix(input);
    resultIdl = idlCall( ...
                        "fix($1)", ...
                        "idl", "../functions/idl/idlCall.pro", false, ...
                        input ...
                       );
    assert(isequal(result, resultIdl), 'testDoubleToInt16: Test failed');
    disp("testDoubleToInt16: Test passed");
end

function testDoubleToInt32()
    input = (rand(200, 200, 200, 'double') - 0.5) * 300;
    result = idlLong(input);
    resultIdl = idlCall( ...
                        "long($1)", ...
                        "idl", "../functions/idl/idlCall.pro", false, ...
                        input ...
                       );
    assert(isequal(result, resultIdl), 'testDoubleToInt32: Test failed');
    disp("testDoubleToInt32: Test passed");
end
