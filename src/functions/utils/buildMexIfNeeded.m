function [success, mexPath] = buildMexIfNeeded(relPath, workingDir)
    srcFile = relToAbsPath(relPath, workingDir);

    if ~exist(srcFile, 'file')
        warning('Source file not found: %s', srcFile);
        success = false;
        mexPath = "";
        return
    end

    mexExtension = mexext();
    [srcDir, baseName, ~] = fileparts(srcFile);
    mexFile = fullfile(srcDir, [baseName '.' mexExtension]);

    needsCompile = true;
    if exist(mexFile, 'file')
        srcFileInfo = dir(srcFile);
        mexFileInfo = dir(mexFile);
        
        needsCompile = srcFileInfo.datenum > mexFileInfo.datenum;
    end

    if needsCompile
        fprintf('Compiling %s...\n', srcFile);

        originalDir = pwd;
        success = false;

        try
            cd(srcDir);

            compileFlags = {'-O'};
            if ismac || isunix
                compileFlags = [compileFlags, 'CFLAGS="\$CFLAGS -fPIC"'];
            end

            mex(compileFlags{:}, srcFile);

            if ~exist(mexFile, 'file')
                error('Compilation failed - no output file created');
            end

            fprintf('Successfully compiled: %s\n', mexFile);
            success = true;

        catch mexError
            cd(originalDir);
            fprintf('Compilation failed:\n%s\n', mexError.message);
            mexPath = '';
            return
        end

        cd(originalDir);
    else
        fprintf('Using existing mex file: %s\n', mexFile);
        success = true;
    end

    mexPath = mexFile;
end
