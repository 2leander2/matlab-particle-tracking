function scaledImage = bytscl(image)
    % NOTE: this should be 1:1 per documentation, but it is not. I have
    % tried a lot, but I cannot get it to match IDL's bytscl function. It
    % has something to do with a very specific way of rounding the values
    % and the way the image is casted to uint8. Which is why for now, we
    % will actually use the IDL function per idlCall. If we wouldn't we'd
    % still get a pretty good result, but not exactly the same.

    % TEMPORARY WORKAROUND:

    % scaledImage = idlCall("bytscl($1)", false, false, image);
    % return

    % ACTUAL IMPLEMENTATION:
    top = 255;
    image = double(image); % For now, let's focus on floats and doubles.

    minimum = min(image(:));
    maximum = max(image(:));

    if isfloat(image)
        scaledImage = (top + 0.9999) .* (image - minimum) ./ (maximum - minimum);
    else % This branch, right now, is not used. But it is here for future reference.
        if maximum - minimum < 2^22
            scale = (2^22 * (top + 1)) / (maximum - minimum);
            scaledImage = ((image - minimum) .* scale - 1) * 2^22;
        else
            scaledImage = (top + 1) .* (image - minimum - 1) ./ (maximum - minimum);
        end
    end

    scaledImage = byte(scaledImage);
end
