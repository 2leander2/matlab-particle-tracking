function outputData = idlCall(idlFunction, dispOutput, pauseDialog, varargin)
    if length(strfind(idlFunction, '$')) ~= length(varargin)
        error(['idlCall.m: Number of array args does not match the ' ...
               'number of format specifiers in the IDL function call']);
    end

    % These paths are relative to the current working directory which in
    % matlab is the directory where the first script was run from. This
    % will be hardcoded, because the only place where this is called from
    % is the test scripts (ideally). I say ideally, because right now we
    % rely on idl's bytscl and sort functions, which needs to be addressed
    % anyway though because we want this whole project to be
    % self-contained.
    idlPath = "idl";
    idlCallFile = "../functions/idlBridge/idlCall.pro";
    % Path will be passed to IDL, so for robustness, it should be absolute
    idlRoutinesDir = relToAbsPath("../../idl_routines/");

    hasOutput = idlFunctionHasOutput(idlFunction);
    hasInput = ~isempty(varargin);
    [inputTempFile, outputTempFile] = createTempFiles(hasInput, hasOutput, varargin{:});

    tempIdlCallFile = prepareTempIdlCallFile(idlFunction, idlCallFile, hasOutput, varargin{:});
    idlLauncherScriptFile = createIdlLauncherScriptFile(tempIdlCallFile, ...
                                                        idlRoutinesDir, ...
                                                        inputTempFile, ...
                                                        outputTempFile, ...
                                                        pauseDialog);

    [status, output] = callLaunchCommand(idlPath, idlLauncherScriptFile);
    if dispOutput
        disp('idlCall.m: IDL output:');
        disp(output);
    end

    if status ~= 0 || isempty(output) || contains(output, 'Error')
        cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile);
        error('idlCall.m: IDL call failed');
    end

    if hasOutput
        outputData = readOutputFile(outputTempFile);
        if isempty(outputData)
            cleanUp(inputTempFile, outputTempFile, tempIdlCallFile, idlLauncherScriptFile);
            error('idlCall.m: IDL call did not return any output');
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
            dataType = class(inputData);
            if dataType == "logical"
                inputData = uint8(inputData);
                dataType = class(inputData);
            end
            h5create(inputTempFile, datasetName, dataSize, 'Datatype', dataType);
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
        idlCallFileContent = strrep(idlCallFileContent, 'FUNCTION_NAME(inputs)', idlFunction);
    else
        idlCallFileContent = strrep(idlCallFileContent, 'FUNCTION_NAME, inputs', idlFunction);
    end
    idlCallFileContent = strrep(idlCallFileContent, idlCallFileName, ...
                                strcat(idlCallFileName, '_temp'));
    tempIdlCallFileName = strcat(idlCallFileName, '_temp');
    tempIdlCallFile = fullfile(idlCallFileDir, strcat(tempIdlCallFileName, ".pro"));
    fid = fopen(tempIdlCallFile, 'w');
    fprintf(fid, '%s', idlCallFileContent);
    fclose(fid);
end

function idlLauncherScriptFile = createIdlLauncherScriptFile(tempIdlCallFile, ...
                                                             idlRoutinesDir, ...
                                                             inputTempFile, ...
                                                             outputTempFile, ...
                                                             pauseDialog)
    [tempIdlCallFileDir, tempIdlCallFileName, ~] = fileparts(tempIdlCallFile);

    executeCommand = sprintf('%s, ''%s'', ''%s'', ''%s''', ...
                             tempIdlCallFileName, idlRoutinesDir, inputTempFile, outputTempFile);
    idlCommands = [
                   ".compile " + tempIdlCallFileName ...
                   executeCommand ...
                  ];

    if pauseDialog
        idlCommands = [idlCommands, "t=DIALOG_MESSAGE('Done', /INFORMATION)"];
    end

    idlLauncherScriptFile = fullfile(tempIdlCallFileDir, 'idlScript.pro');
    fid = fopen(idlLauncherScriptFile, 'w');
    fprintf(fid, '%s\n', idlCommands);
    fclose(fid);
end

function [status, output] = callLaunchCommand(idlPath, idlLauncherScriptFile)
    [idlLauncherScriptDir, ~, ~] = fileparts(idlLauncherScriptFile);

    setenv('IDL_PATH', ['<IDL_DEFAULT>;' relToAbsPath(idlLauncherScriptDir)]);
    [status, output] = system(sprintf('"%s" -e "@%s"', ...
                                      idlPath, relToAbsPath(idlLauncherScriptFile)));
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
