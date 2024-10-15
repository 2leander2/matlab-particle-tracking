function outputData = idlCall(idlFunction, idlPath, idlCallFile, varargin)
    % ----------------------------------------------------------------------------
    % This function calls an IDL function with the specified arguments.
    % The function is called by executing a system command that compiles the idlCall.pro file
    % and then calls the specified IDL function with the arguments.
    % The input arrays are serialized into temporary HDF5 files and passed to IDL.
    % The output is deserialized and returned as a MATLAB array.
    % Known issues/limitations:
    % - Sometimes, when IDL executes quickly, the idlLauncherScript cannot be deleted.
    % Inputs:
    %   idlFunction: The function to be executed in IDL (with format specifiers).
    %   idlPath: Path to the IDL executable.
    %   idlCallFile: Path of the idlCall.pro file.
    %   varargin: The input arrays to be passed to the IDL function.
    % Outputs:
    %   outputData: The output data returned by the IDL function.
    % ----------------------------------------------------------------------------
    
    if length(strfind(idlFunction, '%')) ~= length(varargin)
        error('Number of array args does not match the number of format specifiers in the IDL function call');
    end

    tempFiles = createTempFiles(varargin{:});

    tempIdlCallFile = prepareTempIdlCallFile(idlFunction, idlCallFile, varargin{:});
    idlLauncherScriptFile = createIdlLauncherScriptFile(idlFunction, tempIdlCallFile, tempFiles);

    [status, output] = callLaunchCommand(idlPath, idlLauncherScriptFile);
    disp(output);

    if status ~= 0 || isempty(output) || contains(output, 'Error')
        cleanUp(tempFiles, tempIdlCallFile, idlLauncherScriptFile);
        error('IDL call failed');
    end

    outputData = readOutputFile(tempFiles{1});
    if isempty(outputData)
        cleanUp(tempFiles, tempIdlCallFile, idlLauncherScriptFile);
        error('IDL call did not return any output');
    end

    cleanUp(tempFiles, tempIdlCallFile, idlLauncherScriptFile);
end

function tempFiles = createTempFiles(varargin)
    tempFiles = cell(1, length(varargin) + 1);
    tempFiles{1} = tempname;
    fid = fopen(tempFiles{1}, 'wb');
    fclose(fid);
    for i = 2:length(varargin) + 1
        arg = varargin{i - 1};
        byteStream = serializeArr(arg);
        
        tempFiles{i} = tempname;
        fid = fopen(tempFiles{i}, 'wb');
        fwrite(fid, byteStream, 'uint8');
        fclose(fid);
    end
end

function tempIdlCallFile = prepareTempIdlCallFile(idlFunction, idlCallFile, varargin)
    [idlCallFileDir, idlCallFileName, ~] = fileparts(idlCallFile);
    idlCallFileDir = relToAbsPath(idlCallFileDir);

    idlCallFileContent = fileread(idlCallFile);
    idlCallFileContent = strrep(idlCallFileContent, 'FUNCTION_NAME', extractBetween(idlFunction, 1, strfind(idlFunction, '(') - 1));
    inputsStr = '';
    for i = 1:length(varargin)
        inputsStr = strcat(inputsStr, sprintf('inputs[%d], ', i - 1));
    end
    idlCallFileContent = strrep(idlCallFileContent, 'ARRAY_INPUTS', inputsStr(1:end-1));
    idlCallFileContent = strrep(idlCallFileContent, idlCallFileName, strcat(idlCallFileName, '_temp'));

    tempIdlCallFileName = strcat(idlCallFileName, '_temp');
    tempIdlCallFile = fullfile(idlCallFileDir, strcat(tempIdlCallFileName, ".pro"));
    fid = fopen(tempIdlCallFile, 'w');
    fprintf(fid, '%s', idlCallFileContent);
    fclose(fid);
end

function idlLauncherScriptFile = createIdlLauncherScriptFile(idlFunction, tempIdlCallFile, tempFiles)
    [tempIdlCallFileDir, tempIdlCallFileName, ~] = fileparts(tempIdlCallFile);
    tempIdlCallFileDir = relToAbsPath(tempIdlCallFileDir);

    tempFilesString = sprintf('''%s'', ', tempFiles{:});
    tempFilesString = tempFilesString(1:end-2);
    executeCommand = sprintf('%s, ''%s'', [ %s ]', tempIdlCallFileName, idlFunction, tempFilesString);

    idlCommands = [
        ".compile " + tempIdlCallFileName ...
        executeCommand ...
        "exit"
    ];

    idlLauncherScriptFile = fullfile(tempIdlCallFileDir, 'idlScript.pro');
    fid = fopen(idlLauncherScriptFile, 'w');
    fprintf(fid, '%s\n', idlCommands);
    fclose(fid);
end

function [status, output] = callLaunchCommand(idlPath, idlLauncherScriptFile)
    [idlLauncherScriptDir, ~, ~] = fileparts(idlLauncherScriptFile);
    idlLauncherScriptDir = relToAbsPath(idlLauncherScriptDir);

    setenv('IDL_PATH', ['<IDL_DEFAULT>;' idlLauncherScriptDir]);
    [status, output] = system(sprintf('"%s" -e "@%s"', idlPath, idlLauncherScriptFile));
end

function outputData = readOutputFile(outputFile)
    outputFile = fopen(outputFile, 'rb');
    outputData = fread(outputFile, inf, 'uint8');
    fclose(outputFile);
    if isempty(outputData)
        outputData = [];
    end
    outputData = deserializeArr(outputData);
end

function cleanUp(tempFiles, tempIdlCallFile, idlLauncherScriptFile)
    for i = 1:length(tempFiles)
        delete(tempFiles{i});
    end
    delete(tempIdlCallFile);
    delete(idlLauncherScriptFile);
end

function absPath = relToAbsPath(relPath)
    currentDir = pwd;
    cd(relPath)
    absPath = pwd;
    cd(currentDir);
end

function byteStream = serializeArr(arr)
    % ----------------------------------------------------------------------------
    % This function serializes an array into a byte stream.
    % The first byte represents the data type of the array (uint8).
    % The next byte represents the number of dimensions of the array (n) (uint8).
    % The next n bytes represent the size of each dimension (uint32).
    % The remaining bytes represent the elements of the array (data type depending on the first byte).
    % Every information is serialized into a uint8 byte stream.
    % The interpretation of the byte stream is done by the IDL procedure.
    % Inputs:
    %   arr - The array to be serialized
    % Outputs:
    %   byteStream - The serialized byte stream
    % ----------------------------------------------------------------------------
    dataType = class(arr);
    % Below are all the data types supported by IDL.
    switch dataType
        case 'uint8'
            dataType = uint8(1);
        case 'int16'
            dataType = uint8(2);
        case 'uint16'
            dataType = uint8(3);
        case 'int32'
            dataType = uint8(4);
        case 'uint32'
            dataType = uint8(5);
        case 'int64'
            dataType = uint8(6);
        case 'uint64'
            dataType = uint8(7);
        case 'single'
            dataType = uint8(8);
        case 'double'
            dataType = uint8(9);
        otherwise
            error('Unsupported data type');
    end
    numDims = uint8(ndims(arr));
    dimSizes = zeros(1, numDims, 'uint32');
    for i = 1:numDims
        dimSizes(i) = uint32(size(arr, i));
    end
    dimSizes = typecast(dimSizes(:), 'uint8');
    arrData = typecast(arr(:), 'uint8');
    byteStream = [dataType; numDims; dimSizes; arrData];
end

function arr = deserializeArr(byteStream)
    % ----------------------------------------------------------------------------
    % This function deserializes a byte stream into a MATLAB array.
    % The first byte represents the data type of the array (uint8).
    % The second byte represents the number of dimensions (uint8).
    % The next bytes represent the sizes of the dimensions (each is a uint32).
    % The remaining bytes represent the actual data of the array.
    % Inputs:
    %   byteStream - The serialized byte stream to be deserialized
    % Outputs:
    %   arr - The deserialized MATLAB array
    % ----------------------------------------------------------------------------
    
    byteStream = uint8(byteStream);
    dataType = byteStream(1);
    numDims = double(byteStream(2));
    dimSizes = zeros(1, numDims, 'uint32');

    idx = 3;
    for i = 1:numDims
        dimSizes(i) = typecast(byteStream(idx:idx+3), 'uint32');
        idx = idx + 4;
    end
    
    switch dataType
        case 1
            arr = byteStream(idx:end);
        case 2
            arr = typecast(byteStream(idx:end), 'int16');
        case 12
            arr = typecast(byteStream(idx:end), 'uint16');
        case 3
            arr = typecast(byteStream(idx:end), 'int32');
        case 13
            arr = typecast(byteStream(idx:end), 'uint32');
        case 14
            arr = typecast(byteStream(idx:end), 'int64');
        case 15
            arr = typecast(byteStream(idx:end), 'uint64');
        case 4
            arr = typecast(byteStream(idx:end), 'single');
        case 5
            arr = typecast(byteStream(idx:end), 'double');
        otherwise
            error('Unsupported data type in deserialization');
    end
    if (numDims > 1)
        arr = reshape(arr, dimSizes);
    else
        arr = arr';
    end
end