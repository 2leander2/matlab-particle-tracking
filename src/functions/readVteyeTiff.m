function image = readVteyeTiff(filePath)
    % This function reads a VTEye-style TIFF file using Bio-Formats in MATLAB.
    % Inputs:
    %   fn: Filename of the TIFF file
    % Outputs:
    %   image: 3D image array (either uint8 or single, depending on the bit depth)

    addpath(genpath('../../toolboxes/bfmatlab'));

    % Add Bio-Formats library to the Java class path
    bfCheckJavaPath();

    % Create the Bio-Formats reader
    reader = bfGetReader(filePath);

    % Get image dimensions
    numImages = reader.getImageCount();
    sizeX = reader.getSizeX();
    sizeY = reader.getSizeY();
    bitsPerPixel = reader.getBitsPerPixel();

    % Determine the data type based on bits per pixel
    if bitsPerPixel == 8
        image = zeros(sizeY, sizeX, numImages, 'uint8');
    else
        image = zeros(sizeY, sizeX, numImages, 'single');
    end

    % Read all the images
    for i = 1:numImages
        plane = bfGetPlane(reader, i);
        if bitsPerPixel ~= 8
            plane = single(plane);
        end
        image(:,:,i) = plane;
    end

    % Close the reader
    reader.close();

    % Print success message
    fprintf('Successfully read the file: %s\n', filePath);
end