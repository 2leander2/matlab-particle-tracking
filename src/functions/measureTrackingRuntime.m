function runtime = measureTrackingRuntime(image, lnoise, lobject)
    tic;

    imageBpassed = bpass3d(image, lnoise, lobject);
    % TODO: add other tracking functions here

    runtime = toc;
end