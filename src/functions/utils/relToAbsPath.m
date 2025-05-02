function absPath = relToAbsPath(relPath, workingDir)
    % RELTOABSPATH  Convert a relative path to an absolute path
    %
    %   ABSPATH = RELTOABSPATH(RELPATH) converts the relative path RELPATH
    %   to an absolute path.
    %
    %   ABSPATH = RELTOABSPATH(RELPATH, WORKINGDIR) converts the relative
    %   path RELPATH to an absolute path with respect to the working
    %   directory WORKINGDIR.

    if nargin < 2
        workingDir = pwd;
    end

    relPath = char(relPath);
    workingDir = char(workingDir);

    file = java.io.File([workingDir filesep relPath]);
    absPath = char(file.getCanonicalPath());
end
