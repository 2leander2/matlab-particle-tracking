function output = convol(image, kernel)
    if size(kernel, 1) > 1
        error("convol.m: Expected row-vector kernel");
    end

    kernelLength = length(kernel);
    padSize = floor(kernelLength / 2);

    [rows, cols] = size(image);
    output = zeros(rows, cols, 'like', image);
    validCols = (1 + padSize):(cols - padSize);

    for j = validCols
        neighborhoods = image(:, (j - padSize):(j + padSize));
        output(:, j) = sum(neighborhoods .* kernel, 2);
    end
end
