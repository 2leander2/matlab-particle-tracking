function runtime = measureTrackingRuntime(image, lnoise, lobject)
    % MEASURETRACKINGRUNTIME  Measure the runtime of the tracking functions
    %
    %   RUNTIME = MEASURETRACKINGRUNTIME(IMAGE, LNOISE, LOBJECT) measures the
    %   runtime of the tracking functions on the given IMAGE with the given
    %   parameters LNOISE and LOBJECT.

    tic;

    imageBpassed = bpass3d(image, lnoise, lobject);
    % TODO: add other tracking functions here

    runtime = toc;
end