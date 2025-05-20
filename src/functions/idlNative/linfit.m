function result = linfit(x, y)

    % Heavily simplified version of the original linfit function, because
    % it is only used once and in our case with no keywords and only in
    % single precision.

    nx = numel(x);
    ny = numel(y);

    if nx ~= ny
        error('linfit.m: x and y must be vectors of equal length.');
    end

    sdev = single(1);
    nsdev = int32(0);

    ss = nx;
    sx = total(x);
    sy = total(y);
    t = x - sx ./ ss;
    b = total(t .* y);

    st2 = total(t.^2);
    b = b ./ st2;
    a = (sy - sx .* b) ./ ss;

    sdeva = sqrt((single(1) + sx .* sx ./ (ss * st2)) ./ ss);
    sdevb = sqrt(single(1) ./ st2);
    covar = -sx ./ (ss .* st2);
    covar = [sdeva.^2, covar; covar, sdevb.^2];

    yfit = b .* x + a;

    chisqr = total((y - yfit).^2);
    prob = single(1);
    sdevdat = sqrt(chisqr ./ (nx - 2));
    sdeva = sdeva .* sdevdat;
    sdevb = sdevb .* sdevdat;

    result = [a; b];
end
