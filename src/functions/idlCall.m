function arr = idlCall(idlFunction, idlPath, idlCallFilePath, varargin)
    % ----------------------------------------------------------------------------
    % This function calls an IDL function with the specified arguments.
    % The function is called by executing a system command that compiles the idlCall.pro file
    % and then calls the specified IDL function with the arguments.
    % The input arrays are serialized into temporary files and passed to IDL.
    % The output is deserialized and returned as a MATLAB array.
    % Inputs:
    %   idlFunction: The function to be executed in IDL (with format specifiers).
    %   idlPath: Path to the IDL executable.
    %   idlCallFilePath: Path to the idlCall.pro file.
    %   varargin: The input arrays to be passed to the IDL function.
    % Outputs:
    %   arr: The output array returned by the IDL function.
    % ----------------------------------------------------------------------------
    
    if length(strfind(idlFunction, '%')) ~= length(varargin)
        error('Number of array args does not match the number of format specifiers in the IDL function call');
    end

    % Write the serialized arrays to temporary files
    tempFiles = cell(1, length(varargin));
    for i = 1:length(varargin)
        byteStream = serializeArr(varargin{i});
        
        tempFiles{i} = tempname;
        disp(tempFiles{i});
        fid = fopen(tempFiles{i}, 'wb');
        fwrite(fid, byteStream, 'uint8');
        fclose(fid);
    end

    % Prepare the command to call the IDL function
    escapedFunction = ['"', idlFunction, '"'];
    commandParts = cell(1, length(tempFiles) + 1);
    commandParts{1} = sprintf('%s -e "@%s & idlCall, %s"', idlPath, idlCallFilePath, escapedFunction);
    for i = 1:length(tempFiles)
        commandParts{i+1} = tempFiles{i};
    end
    command = strjoin(commandParts, ' ');

    % Call the IDL function
    [status, output] = system(command);

    if status ~= 0
        error('IDL call failed with message: %s', output);
    end

    % Deserialize and set the output array
    arr = deserializeArr(output);

    % Clean up temporary files
    for i = 1:length(tempFiles)
        delete(tempFiles{i});
    end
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
    switch dataType
        case 'double'
            dataType = uint8(1);
        case 'single'
            dataType = uint8(2);
        case 'int8'
            dataType = uint8(3);
        case 'int16'
            dataType = uint8(4);
        case 'int32'
            dataType = uint8(5);
        case 'int64'
            dataType = uint8(6);
        case 'uint8'
            dataType = uint8(7);
        case 'uint16'
            dataType = uint8(8);
        case 'uint32'
            dataType = uint8(9);
        case 'uint64'
            dataType = uint8(10);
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
            arr = typecast(byteStream(idx:end), 'double');
        case 2
            arr = typecast(byteStream(idx:end), 'single');
        case 3
            arr = typecast(byteStream(idx:end), 'int8');
        case 4
            arr = typecast(byteStream(idx:end), 'int16');
        case 5
            arr = typecast(byteStream(idx:end), 'int32');
        case 6
            arr = typecast(byteStream(idx:end), 'int64');
        case 7
            arr = byteStream(idx:end);  % uint8 data doesn't need typecast
        case 8
            arr = typecast(byteStream(idx:end), 'uint16');
        case 9
            arr = typecast(byteStream(idx:end), 'uint32');
        case 10
            arr = typecast(byteStream(idx:end), 'uint64');
        otherwise
            error('Unsupported data type in deserialization');
    end
    
    arr = reshape(arr, dimSizes);
end