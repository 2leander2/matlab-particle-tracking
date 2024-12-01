function scaledImage = bytscl(image, top)
    if nargin < 2
        top = 255;
    end

    minimum = min(image(:));
    maximum = max(image(:));

    if (isfloat(image))
        scaledImage = (top + 0.9999) .* (image - minimum) ./ (maximum - minimum);
    else
        scaledImage = (top + 1) .* (image - minimum - 1) ./ (maximum - minimum);
    end

    scaledImage = uint8(scaledImage);
end