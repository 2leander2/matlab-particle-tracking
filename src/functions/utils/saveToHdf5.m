function saveToHdf5(filename, datasetname, data)
    if isfile(filename)
        info = h5info(filename);
        names = {info.Datasets.Name};
        if any(strcmp(names, strrep(datasetname, '/', '')))
            fileattrib(filename, '+w');
            delete(filename);
        end
    end

    h5create(filename, datasetname, size(data));
    h5write(filename, datasetname, data);
end
