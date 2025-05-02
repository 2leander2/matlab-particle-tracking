function convolved = convol(image, kernel)
    [m, n] = size(image);
    kernel = flip(kernel);
    convolved = convn(image, kernel, 'valid');
    % Pad the image with zeros
    convolved = padarray(convolved, ...
                         [floor((m - size(convolved, 1)) / 2), ...
                          floor((n - size(convolved, 2)) / 2)], 0, 'both');
end
