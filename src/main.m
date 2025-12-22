function main()
    dbstop if error;
    addpath(genpath('../functions'));

    tiffStackRaw = 'C:/Users/LeanderKroth/Documents/dyn_28.10.15/images/dyn_28.10.15_vol001_t0001.tif';
    imageRaw = readVteyeTiff(tiffStackRaw);

    % Show the 3d stack as volshow
    figure('Name', 'Raw Image Volume Visualization');
    viewer = viewer3d('BackgroundColor', [0 0 0], 'BackgroundGradient', 'off');
    colormap = gray(256);
    alphamap = linspace(0.3, 1, 256);
    vol = volshow(imageRaw, ...
                  'Parent', viewer, ...
                  'RenderingStyle', 'MaximumIntensityProjection', ...
                  'Colormap', colormap, ...
                  'Alphamap', alphamap);
end
