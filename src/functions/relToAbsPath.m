function absPath = relToAbsPath(relPath, workingDir)
    if nargin < 2
        workingDir = pwd;
    end

    relPath = char(relPath);
    workingDir = char(workingDir);

    %build absolute path
    file = java.io.File([workingDir filesep relPath]);
    absPath = char(file.getCanonicalPath());
end