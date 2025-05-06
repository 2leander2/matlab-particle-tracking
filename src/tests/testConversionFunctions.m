function testConversionFunctions()
    dbstop if error;
    addpath(genpath('../functions'));

    numIterations = 10;

    inputDataTypes = {'uint8', 'int64', 'single', 'double'};
    outputDataTypes = {'uint8', 'int16', 'uint16', 'int32'};

    for i = 1:numIterations
        fprintf('testConversionFunctions.m: Iteration: %d\n', i);
        for j = 1:length(inputDataTypes)
            inputDataType = inputDataTypes{j};
            for k = 1:length(outputDataTypes)
                outputDataType = outputDataTypes{k};
                fprintf('testConversionFunctions.m: Testing conversion from %s to %s\n', ...
                        inputDataType, outputDataType);
                testParameters(inputDataType, outputDataType);
            end
        end
    end

    disp("testConversionFunctions.m: All tests passed");
end

function testParameters(inputDataType, outputDataType)
    input = (rand(200, 200, 200) - 0.5) * 300;
    switch inputDataType
        case 'uint8'
            input = uint8(input);
        case 'int64'
            input = int64(input);
        case 'single'
            input = single(input);
        case 'double'
            input = double(input);
        otherwise
            error('testConversionFunctions.m: Unsupported data type: %s', dataType);
    end
    switch outputDataType
        case 'uint8'
            outputDataTypeFunction = @byte;
            outputDataTypeFunctionIdl = 'byte';
        case 'int16'
            outputDataTypeFunction = @idlFix;
            outputDataTypeFunctionIdl = 'fix';
        case 'uint16'
            outputDataTypeFunction = @uint;
            outputDataTypeFunctionIdl = 'uint';
        case 'int32'
            outputDataTypeFunction = @long;
            outputDataTypeFunctionIdl = 'long';
        otherwise
            error('testConversionFunctions.m: Unsupported data type: %s', dataType);
    end
    result = outputDataTypeFunction(input);
    resultIdl = idlCall(sprintf("%s($1)", outputDataTypeFunctionIdl), false, false, input);
    assert(isequal(result, resultIdl), 'testConversionFunctions.m: Test failed');
    disp("testConversionFunctions.m: Test passed");
end
