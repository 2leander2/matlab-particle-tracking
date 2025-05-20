function result = unshade2(images)
    % TODO: add poly option

    poly = int32(2);

    [numx, numy, numz] = size(images);

    sumay = total(images, 2);
    sumaz = total(sumay, 2);
    % Numerical error on idlPolyfit because I can't be bothered to
    % carefully implement the IDL poly_fit routine.
    xvec = idlPolyfit(single(0:numx - 1)', sumaz, poly);
    sumax = total(images, 1);
    sumaz2 = total(sumax, 2);
    yvec = idlPolyfit(single(0:numy - 1)', sumaz2, poly);

    unita = zeros(numy, 1, "single") + 1;
    unshader = xvec * unita';
    unitb = zeros(numx, 1, "single") + 1;
    unshader2 = unitb * yvec';
    unshader = single(1) ./ (unshader .* unshader2);

    newimages = zeros(numx, numy, numz, "single");
    for i = 1:numz
        newimages(:, :, i) = images(:, :, i) .* unshader;
    end

    [mmin, mmax] = bounds(newimages(:));
    newimages = (newimages - mmin) .* (254.0 ./ (mmax - mmin));
    result = newimages;
end
