function pythonInit()
    pe = pyenv;
    if pe.Status == "NotLoaded"
        [file, path] = uigetfile('*.exe', 'Select your python.exe');
        if isequal(file,0)
            disp('No Python executable selected. Python will not be initialized.');
        else
            pythonExePath = fullfile(path, file);
            try
                pyenv('Version', pythonExePath);
                disp(['Python interpreter set to: ', pythonExePath]);
            catch ME
                disp(['Failed to set Python interpreter: ', ME.message]);
            end
        end
    else
        disp(['Python already loaded: ', pe.Executable]);
    end
end