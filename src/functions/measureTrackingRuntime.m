function runtime = measureTrackingRuntime(image, lnoise, lobject, diameter, separation, threshold)
    % MEASURETRACKINGRUNTIME  Measure the runtime of the tracking functions
    %
    %   RUNTIME = MEASURETRACKINGRUNTIME(IMAGE, LNOISE, LOBJECT, DIAMETER,
    %   SEPARATION, THRESHOLD) measures the runtime of the tracking
    %   functions on the given IMAGE with the given parameters.

    tic;

    imageBpassed = bpass3d(image, lnoise, lobject);
    features = feature3d(imageBpassed, diameter, 'separation', separation, 'threshold', threshold);
    % TODO add other functions here when implemented

    runtime = toc;
end
