function writeTiffStack(imageStack, filename)
    % Writes a 3D image stack to a multi-page TIFF file.
    % Inputs:
    %   imageStack - A 3D matrix (H x W x D) where each slice is a 2D image.
    %   filename   - A string specifying the output filename (e.g., 'output.tiff').
    
    % Validate input dimensions
    if ndims(imageStack) ~= 3
        error('Input imageStack must be a 3D matrix.');
    end
    
    % Write the first slice to create the TIFF file
    imwrite(imageStack(:,:,1), filename, 'tiff');
    
    % Append the remaining slices
    for k = 2:size(imageStack, 3)
        imwrite(imageStack(:,:,k), filename, 'tiff', 'WriteMode', 'append');
    end
    
    fprintf('Successfully written %d slices to %s.\n', size(imageStack, 3), filename);
end