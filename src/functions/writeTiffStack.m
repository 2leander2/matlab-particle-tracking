function writeTiffStack(imageStack, filename)
    % Writes a 3D image stack to a multi-page TIFF file using Tiff class.
    % Inputs:
    %   imageStack - A 3D matrix (H x W x D) where each slice is a 2D image
    %   filename - String specifying the output filename (e.g., 'output.tiff')
    
    % Input validation
    if ndims(imageStack) ~= 3
        error('Input imageStack must be a 3D matrix.');
    end
    
    % Get image dimensions
    [width, height, depth] = size(imageStack);
    
    % Create a new TIFF object
    t = Tiff(filename, 'w');
    
    % Write each slice
    for k = 1:depth
        % Set tags for the current directory
        t.setTag('ImageLength', height);
        t.setTag('ImageWidth', width);
        t.setTag('Photometric', Tiff.Photometric.MinIsBlack);
        t.setTag('BitsPerSample', 16);
        t.setTag('SamplesPerPixel', 1);
        t.setTag('PlanarConfiguration', Tiff.PlanarConfiguration.Chunky);
        
        % Write the current slice
        t.write(uint16(imageStack(:,:,k)'));
        
        % Create a new directory for the next slice if not the last one
        if k < depth
            t.writeDirectory();
        end
    end
    
    % Close the TIFF file
    t.close();
    
    fprintf('Successfully written %d slices to %s.\n', depth, filename);
end