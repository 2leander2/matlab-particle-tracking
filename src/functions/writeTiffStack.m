function writeTiffStack(imageStack, filename)
    % WRITETIFFSTACK  Write a multi-page TIFF image to a file.
    %   It supports 8-bit and 16-bit grayscale images. Adding support for other datatypes should be trivial.
    %   
    %   WRITETIFFSTACK(IMAGESTACK, FILEPATH) writes the multi-page TIFF image specified by IMAGESTACK.
    %
    %   IMAGESTACK is a 3D matrix (x, y, z) where each slice is a 2D image.
    
    if ndims(imageStack) ~= 3
        error('writeTiffStack.m: Input imageStack must be a 3D matrix.');
    end
    
    [width, height, depth] = size(imageStack);
    
    t = Tiff(filename, 'w');

    if isa(imageStack, 'uint8')
        bitsPerSample = 8;
    elseif isa(imageStack, 'uint16')
        bitsPerSample = 16;
    else
        error('writeTiffStack.m: Unsupported data type. Only uint8 and uint16 are supported.');
    end
    
    for k = 1:depth
        t.setTag('ImageLength', height);
        t.setTag('ImageWidth', width);
        t.setTag('Photometric', Tiff.Photometric.MinIsBlack);
        t.setTag('BitsPerSample', bitsPerSample);
        t.setTag('SamplesPerPixel', 1);
        t.setTag('PlanarConfiguration', Tiff.PlanarConfiguration.Chunky);
        
        t.write(imageStack(:,:,k)');
        
        if k < depth
            t.writeDirectory();
        end
    end
    
    t.close();
    
    fprintf('writeTiffStack.m: Successfully written %d slices to %s.\n', depth, filename);
end