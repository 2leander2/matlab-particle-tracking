function absolutePath = relToAbsPath(relativePath)
    [status, info] = fileattrib(relativePath);
    if status
        absolutePath = info.Name;
    end
end

