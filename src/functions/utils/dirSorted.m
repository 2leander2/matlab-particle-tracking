function sortedFiles = dirSorted(path)
    files = dir(path);
    files = files(~ismember({files.name}, {'.', '..'}));

    if isempty(files)
        sortedFiles = files;
        return
    end

    n = length(files);
    numbers = zeros(n, 1);

    for i = 1:n
        [~, name, ~] = fileparts(files(i).name);

        pattern = '\d+$';
        matches = regexp(name, pattern, 'match');

        if ~isempty(matches)
            numbers(i) = str2double(matches{1});
        else
            numbers(i) = inf;
        end
    end

    [~, idx] = sort(numbers);
    sortedFiles = files(idx);
end
