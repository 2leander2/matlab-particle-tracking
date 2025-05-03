function [runtime, runtimeIdl] = compareRuntimes(image, lnoise, lobject, diameter, separation, threshold)
    % COMPARERUNTIMES  Measure the runtimes of the tracking functions
    %
    %   RUNTIME = COMPARERUNTIMES(IMAGE, LNOISE, LOBJECT, DIAMETER,
    %   SEPARATION, THRESHOLD) measures and returns both runtimes of the tracking
    %   functions on the given IMAGE with the given parameters.

    tic;

    imageBpassed = bpass3d(image, lnoise, lobject);
    features = feature3d(imageBpassed, diameter, 'separation', separation, 'threshold', threshold);
    % TODO add other functions here when implemented

    runtime = toc;

    tic;

    imageBpassedIdl = idlCall("bpass3d($1, $2, $3)", true, false, image, lnoise, lobject);
    featuresIdl = idlCall( ...
                          "feature3d($1, $2, separation = $3, threshold = $4)", true, false, ...
                          imageBpassedIdl, diameter, separation, threshold ...
                         );
    % TODO add other functions here when implemented
    runtimeIdl = toc;
end
