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
    %   idlPath: Absolute path to the IDL executable.
    %   idlCallFile: Relative path of the idlCall.pro file.
    %   varargin: The input arrays to be passed to the IDL function.
    % Outputs:
    %   outputData: The output data returned by the IDL function.
    % ----------------------------------------------------------------------------
    
    if length(strfind(idlFunction, '$')) ~= length(varargin)
        error('Number of array args does not match the number of format specifiers in the IDL function call');
    end

    hasOutput = idlFunctionHasOutput(idlFunction);
    hasInput = ~isempty(varargin);
    [inputTempFile, outputTempFile] = createTempFiles(hasInput, hasOutput, varargin{:});

    tempIdlCallFile = prepareTempIdlCallFile(idlFunction, idlCallFile, hasOutput, varargin{:});
    idlLauncherScriptFile = createIdlLauncherScriptFile(tempIdlCallFile, inputTempFile, outputTempFile);

    [status, output] = callLaunchCommand(idlPath, idlLauncherScriptFile);
    disp(output);

    if status ~= 0 || isempty(output) || contains(output, 'Error')
        cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile);
        error('IDL call failed');
    end

    if hasOutput
        outputData = readOutputFile(outputTempFile);
        if isempty(outputData)
            cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile);
            error('IDL call did not return any output');
        end
    end

    % TODO: Find a way to kill the IDL process created bt the system command (cross-platform)
    % This prevents the warning message from being displayed due to the handle not being closed
    % [status, result] = system('taskkill /F /IM idl.exe');
    cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile);
end

function hasOutput = idlFunctionHasOutput(idlFunction)
    hasOutput = contains(idlFunction, '(');
end

function [inputTempFile, outputTempFile] = createTempFiles(hasInput, hasOutput, varargin)
    if hasInput
        inputTempFile = tempname;
        for i = 1:numel(varargin)
            datasetName = ['/input' num2str(i)];
            inputData = varargin{i};
            dataSize = size(inputData);
            h5create(inputTempFile, datasetName, dataSize, 'Datatype', class(inputData));
            h5write(inputTempFile, datasetName, inputData);
        end
    else
        inputTempFile = '';
    end

    if hasOutput
        outputTempFile = tempname;
    else
        outputTempFile = '';
    end
end

function tempIdlCallFile = prepareTempIdlCallFile(idlFunction, idlCallFile, hasOutput, varargin)
    [idlCallFileDir, idlCallFileName, ~] = fileparts(idlCallFile);

    for i = 1:length(varargin)
        idlFunction = strrep(idlFunction, sprintf('$%d', i), sprintf('inputs[%d]', i - 1));
    end
    
    idlCallFileContent = fileread(idlCallFile);
    if hasOutput
        idlCallFileContent = strrep(idlCallFileContent, 'FUNCTION_NAME(INPUTS)', idlFunction);
    else
        idlCallFileContent = strrep(idlCallFileContent, 'FUNCTION_NAME, INPUTS', idlFunction);
    end
    idlCallFileContent = strrep(idlCallFileContent, idlCallFileName, strcat(idlCallFileName, '_temp'));

    tempIdlCallFileName = strcat(idlCallFileName, '_temp');
    tempIdlCallFile = fullfile(idlCallFileDir, strcat(tempIdlCallFileName, ".pro"));
    fid = fopen(tempIdlCallFile, 'w');
    fprintf(fid, '%s', idlCallFileContent);
    fclose(fid);
end

function idlLauncherScriptFile = createIdlLauncherScriptFile(tempIdlCallFile, inputTempFile, outputTempFile)
    [tempIdlCallFileDir, tempIdlCallFileName, ~] = fileparts(tempIdlCallFile);

    executeCommand = sprintf('%s, ''%s'', ''%s''', tempIdlCallFileName, inputTempFile, outputTempFile);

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

    setenv('IDL_PATH', ['<IDL_DEFAULT>;' relToAbsPath(idlLauncherScriptDir)]);
    [status, output] = system(sprintf('"%s" -e "@%s"', idlPath, relToAbsPath(idlLauncherScriptFile)));
end

function outputData = readOutputFile(outputFile)
    outputData = h5read(outputFile, '/output');
end

function cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile)
    if exist(inputTempFile, 'file')
        delete(inputTempFile);
    end
    if exist(outputTempFile, 'file')
        delete(outputTempFile);
    end
    if exist(tempIdlCallFile, 'file')
        delete(tempIdlCallFile);
    end
    if exist(idlLauncherScriptFile, 'file')
        delete(idlLauncherScriptFile);
    end
end