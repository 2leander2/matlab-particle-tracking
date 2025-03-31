function scaledImage = idlBytscl(image, top)
    if nargin < 2
        top = 255;
    end

    minimum = min(image(:));
    maximum = max(image(:));

    if (isfloat(image))
        scaledImage = (top + 0.9999) .* (image - minimum) ./ (maximum - minimum);
    else
        if (maximum - minimum < 2^22)
            scale = (2^22 * (top + 1)) / (maximum - minimum);
            scaledImage = ((image - minimum) .* scale - 1) * 2^22;
        else
            scaledImage = (top + 1) .* (image - minimum - 1) ./ (maximum - minimum);
        end
    end
    
    scaledImage = idlByte(scaledImage);
end