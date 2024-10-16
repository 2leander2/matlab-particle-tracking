function images = readVteyeTiff(filePath)
    % ----------------------------------------------------------------------------
    % This function reads a VTEye-style TIFF file using Bio-Formats in MATLAB.
    % It supports 8-bit and 16-bit grayscale images.
    % Inputs:
    %   filePath: Filename of the TIFF file
    % Outputs:
    %   images: 3D image array (numImages x sizeY x sizeX)
    % ----------------------------------------------------------------------------

    % Add Bio-Formats library to the Java class path
    bfCheckJavaPath();

    reader = bfGetReader(filePath);

    % Get image metadata
    numImages = reader.getImageCount();
    sizeX = reader.getSizeX();
    sizeY = reader.getSizeY();
    bitsPerPixel = reader.getBitsPerPixel();

    % Allocate memory for the image array
    if (bitsPerPixel == 8)
        images = zeros(sizeX, sizeY, numImages, 'uint8');
    else
        images = zeros(sizeX, sizeY, numImages, 'single');
    end

    % Read all the images
    for i = 1:numImages
        plane = bfGetPlane(reader, i);
        % Transpose to match IDL image orientation
        images(:,:,i) = plane';
    end

    reader.close();
    fprintf('Successfully read the file: %s\n', filePath);
end