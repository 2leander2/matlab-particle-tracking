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

    [inputTempFile, outputTempFile] = createTempFiles(varargin{:});

    tempIdlCallFile = prepareTempIdlCallFile(idlFunction, idlCallFile, varargin{:});
    idlLauncherScriptFile = createIdlLauncherScriptFile(tempIdlCallFile, inputTempFile, outputTempFile);

    [status, output] = callLaunchCommand(idlPath, idlLauncherScriptFile);
    disp(output);

    if status ~= 0 || isempty(output) || contains(output, 'Error')
        cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile);
        error('IDL call failed');
    end

    outputData = readOutputFile(outputTempFile);
    if isempty(outputData)
        cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile);
        error('IDL call did not return any output');
    end

    cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile);
end

function [inputTempFile, outputTempFile] = createTempFiles(varargin)
    inputTempFile = tempname;
    for i = 1:numel(varargin)
        datasetName = ['/input' num2str(i)];
        inputData = varargin{i};
        dataSize = size(inputData);
        h5create(inputTempFile, datasetName, dataSize, 'Datatype', class(inputData));
        h5write(inputTempFile, datasetName, inputData);
    end

    outputTempFile = tempname;
    % Note: it's possible the following two lines can be removed, this needs to be tested.
    fid = fopen(outputTempFile, 'wb');
    fclose(fid);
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
    idlCallFileContent = strrep(idlCallFileContent, 'INPUTS', inputsStr(1:end-1));
    idlCallFileContent = strrep(idlCallFileContent, idlCallFileName, strcat(idlCallFileName, '_temp'));

    tempIdlCallFileName = strcat(idlCallFileName, '_temp');
    tempIdlCallFile = fullfile(idlCallFileDir, strcat(tempIdlCallFileName, ".pro"));
    fid = fopen(tempIdlCallFile, 'w');
    fprintf(fid, '%s', idlCallFileContent);
    fclose(fid);
end

function idlLauncherScriptFile = createIdlLauncherScriptFile(tempIdlCallFile, inputTempFile, outputTempFile)
    [tempIdlCallFileDir, tempIdlCallFileName, ~] = fileparts(tempIdlCallFile);
    tempIdlCallFileDir = relToAbsPath(tempIdlCallFileDir);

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
    idlLauncherScriptDir = relToAbsPath(idlLauncherScriptDir);

    setenv('IDL_PATH', ['<IDL_DEFAULT>;' idlLauncherScriptDir]);
    [status, output] = system(sprintf('"%s" -e "@%s"', idlPath, idlLauncherScriptFile));
end

function outputData = readOutputFile(outputFile)
    outputData = h5read(outputFile, '/output');
end

function cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile)
    delete(inputTempFile);
    delete(outputTempFile);
    delete(tempIdlCallFile);
    delete(idlLauncherScriptFile);
end

function absPath = relToAbsPath(relPath)
    currentDir = pwd;
    cd(relPath)
    absPath = pwd;
    cd(currentDir);
end