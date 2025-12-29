function [p, chisq] = idlPolyfitWithChisq(x, y, ndegree)
    if numel(x) ~= numel(y)
        error('x and y must have the same number of elements.');
    end
    x = x(:);
    y = y(:);
    n = numel(x);
    m = ndegree + 1;

    x = double(x);
    y = double(y);

    vander = zeros(n, m);
    for j = 0:ndegree
        vander(:, j + 1) = x.^double(j);
    end

    a = (vander' * vander) \ (vander' * y);
    p = flip(a)';

    yFit = vander * a;
    chisq = sum((y - yFit).^2);
end

