function testReadVteyeTiffIdl()
    % ----------------------------------------------------------------------------
    % Checks if the IDL and MATLAB code produce the same results when reading a TIFF stack.
    % ----------------------------------------------------------------------------
    
    tiffStack = '../../data/test_tiff_stacks/cropped_test.tif';
    
    addpath(genpath('../functions'));

    images = readVteyeTiff(tiffStack);
    imagesIdl = idlCall(sprintf('read_vteye_tiff(''%s'')', relToAbsPath(tiffStack)), "idl", "../functions/idl/idlCall.pro");

    relTolerance = 0;
    epsilon = 0;

    desc = sprintf('tol=%.1f%%, eps=%.1e', ...
        relTolerance, epsilon);
    
    assert3dImagesEqual(images, imagesIdl, desc, relTolerance, epsilon, true);
end