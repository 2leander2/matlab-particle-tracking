function scaledImage = bytscl(image, top)
    if nargin < 2
        top = 255;
    end

    minimum = min(image(:));
    maximum = max(image(:));

    if (isfloat(image))
        scaledImage = floor((top + 0.9999) .* (image - minimum) ./ (maximum - minimum));
    else
        assert(false, "bytscl.m: Integer rescaling not implemented.")
    end
    
    scaledImage = uint8(scaledImage);
end