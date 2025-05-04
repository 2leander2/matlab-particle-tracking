function output = convol(image, kernel)
    output = zeros(size(image), 'like', image);

    isRowVector = size(kernel, 1) == 1;
    isColVector = size(kernel, 2) == 1;

    if ~(isRowVector || isColVector)
        error('convol.m: Kernel must be a row or column vector.');
    end

    kernelLength = length(kernel);
    padSize = floor(kernelLength / 2);

    if isRowVector
        validCols = (1 + padSize):(size(image, 2) - padSize);
        for j = validCols
            output(:, j) = sum(image(:, (j - padSize):(j + padSize)) .* kernel, 2);
        end
    else
        validRows = (1 + padSize):(size(image, 1) - padSize);
        for i = validRows
            output(i, :) = sum(image((i - padSize):(i + padSize), :) .* kernel, 1);
        end
    end
end
