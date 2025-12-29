function [y, dy] = polint(xa, ya, x)
    if nargin < 3
        error('polint.m: Syntax - polint(xa, ya, x)');
    end

    n = numel(xa);
    if numel(ya) ~= n
        error('polint.m: Input X and Y vectors must have same number of elements');
    end

    [~, nsIdx] = min(abs(x - xa));
    ns = nsIdx - 1;

    c = ya;
    d = ya;
    y = ya(nsIdx);
    ns = max(0, ns - 1);

    for m = 1:n - 1
        ho = xa(1:n - m) - x;
        hp = xa(m + 1:n) - x;
        w = c(2:n - m + 1) - d(1:n - m);
        den = ho - hp;
        if min(abs(den)) == 0
            error('polint.m: All input X vector values must be distinct');
        end
        den = w ./ den;
        d = hp .* den;
        c = ho .* den;
        if 2 * ns < n - m - 1
            ns = max(0, ns);
            if ns + 1 >= 1 && ns + 1 <= numel(c)
                dy = c(ns + 1);
            else
                dy = 0;
            end
        else
            ns = max(0, min(ns, numel(d) - 1));
            if ns >= 0 && ns + 1 <= numel(d)
                dy = d(ns + 1);
                ns = max(0, ns - 1);
            else
                dy = 0;
                ns = max(0, ns - 1);
            end
        end
        y = y + dy;
    end
end

