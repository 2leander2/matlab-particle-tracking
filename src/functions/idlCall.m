function outputData = idlCall(idlFunction, idlPath, idlCallFile, pauseDialog, varargin)
    % IDLCALL  Calls an IDL function with the specified arguments.
    %
    %   IDLCALL(IDLFUNCTION, IDLPATH, IDLCALLFILE, PAUSEDIALOG, VARARGIN)
    %   calls the IDL function specified by IDLFUNCTION with the arguments
    %   specified by VARARGIN. The IDL executable is specified by IDLPATH
    %   and the IDLCALLFILE is the path to the IDL function call file which
    %   calls the IDL function and returns the output data by writing to an
    %   HDF5 file. Note that all required functions should be next to the
    %   IDLCALLFILE.
    %
    %   IDLFUNCTION is a string that specifies the IDL function to call.
    %       The function should be in the form of: FUNCTION_NAME(INPUTS) or
    %   FUNCTION_NAME, INPUTS where INPUTS is a list of input arguments to
    %       the IDL function.
    %
    %   Example: image = idlCall(sprintf('readVteyeTiff(''%s'')',
    %       "path/to/file.tif", "idl", "idlCall.pro", false); or
    %   idlCall(sprintf("write_tiff_stack, '%s', $1", "path/to/file.tif",
    %       "idl", "idlCall.pro", false, image);
    %

    if length(strfind(idlFunction, '$')) ~= length(varargin)
        error(['idlCall.m: Number of array args does not match the ' ...
               'number of format specifiers in the IDL function call']);
    end

    hasOutput = idlFunctionHasOutput(idlFunction);
    hasInput = ~isempty(varargin);
    [inputTempFile, outputTempFile] = createTempFiles(hasInput, hasOutput, varargin{:});

    tempIdlCallFile = prepareTempIdlCallFile(idlFunction, idlCallFile, hasOutput, varargin{:});
    idlLauncherScriptFile = createIdlLauncherScriptFile(tempIdlCallFile, ...
                                                        inputTempFile, ...
                                                        outputTempFile, ...
                                                        pauseDialog);

    [status, output] = callLaunchCommand(idlPath, idlLauncherScriptFile);
    disp(output);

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
                                                             inputTempFile, ...
                                                             outputTempFile, ...
                                                             pauseDialog)
    [tempIdlCallFileDir, tempIdlCallFileName, ~] = fileparts(tempIdlCallFile);

    executeCommand = sprintf('%s, ''%s'', ''%s''', ...
                             tempIdlCallFileName, inputTempFile, outputTempFile);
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
