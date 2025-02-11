function testConversionFunctions()
    dbstop if error;
    addpath(genpath('../functions'));

    for i = 1:100
        fprintf('testConversionFunctions.m: Iteration: %d\n', i);
        fprintf('testConversionFunctions.m: Testing floating to byte conversion...\n');
        testFloatingToByte();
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