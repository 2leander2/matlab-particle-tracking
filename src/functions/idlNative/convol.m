function output = convol(image, kernel)
    if size(kernel, 1) > 1
        error("convol.m: Expected row-vector kernel");
    end

    kernelLength = length(kernel);
    padSize = floor(kernelLength / 2);

    [rows, cols] = size(image);
    output = zeros(rows, cols, 'like', image);

    for i = 1:rows
        for j = (1 + padSize):(cols - padSize)
            neighborhood = image(i, (j - padSize):(j + padSize));
            output(i, j) = sum(neighborhood .* kernel);
        end
    end
end
