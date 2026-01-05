function [p, chisq] = idlPolyfitWithChisq(x, y, ndegree)
    if numel(x) ~= numel(y)
        error('x and y must have the same number of elements.');
    end
    x = x(:);
    y = y(:);
    n = numel(x);
    m = ndegree + 1;

    x = single(x);
    y = single(y);

    vander = zeros(n, m, 'single');
    for j = 0:ndegree
        vander(:, j + 1) = x.^single(j);
    end

    % Use pinv (SVD) to match IDL's poly_fit behavior
    a = pinv(vander) * y;
    p = a';

    yFit = vander * a;
    chisq = sum((y - yFit).^2);
end
