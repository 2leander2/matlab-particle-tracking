function result = gr3d(data, varargin)
    p = inputParser;
    addParameter(p, 'track', false);
    addParameter(p, 'rmin', single(0));
    addParameter(p, 'rmax', single(10));
    addParameter(p, 'deltar', single(0.01));
    addParameter(p, 'noplot', false);
    parse(p, varargin{:});
    track = p.Results.track;
    rmin = p.Results.rmin;
    rmax = p.Results.rmax;
    deltar = p.Results.deltar;
    noplot = p.Results.noplot;

    nel = numel(data(:, 1));
    tel = nel;
    if track
        tel = nel - 1;
    end
    dim = 3;

    [xmin, xmax] = bounds(data(1, :), "all");
    [ymin, ymax] = bounds(data(2, :), "all");
    dx = xmax - xmin;
    dy = ymax - ymin;
    if (dx < rmax * 2) || (dy < rmax * 2)
        rmax = min(dx, dy) * 0.3;
        warning('gr3d.m: rmax is too large, setting to %.2f', rmax);
    end

    [tmin, tmax] = bounds(data(tel, :), "all");
    nr = (rmax - rmin) / deltar + 1;
    rvec = single(0:nr - 1)' * deltar + rmin;

    count = 0;
    lilnb = 0;
    enone = 0;
    nnbar = 0;
    if ~noplot
        figure;
        cla;
        hold on;
    end
    for t = tmin:tmax
        w = find(data(tel, :) == t);
        nw = numel(w);
        if nw > 2
            fprintf('gr3d.m: %.2f/%.2f\n', t, tmax);
            [tempgr, lilnb, enone] = grPartial(data(1:dim, w), rmin, rmax, deltar, lilnb, enone);
            if count == 0
                resultgr = tempgr;
            else
                resultgr = resultgr + tempgr;
            end
            count = count + 1;
            w2 = find(resultgr > 0.0);
            nw2 = numel(w2);
            % Numerical error below, in order of ?
            nnbar = count / (enone * lilnb * deltar);
            if ~noplot && nw2 > 1
                if dim == 3
                    cla;
                    plot(rvec(w2), resultgr(w2) * nnbar);
                    drawnow;
                end
                if dim == 2 && mod(t - 1, 10) == 0
                    cla;
                    plot(rvec(w2), resultgr(w2) * nnbar);
                    drawnow;
                end
            end
        else
            fprintf('gr3d.m: No particles found at time %.2f\n', t);
        end
    end
    if ~noplot
        hold off;
    end
    resultgr = resultgr * nnbar;
    n = numel(resultgr);
    result = [rvec(1:n), resultgr(1:n)]';
end

function [result, lilnbar, enone] = grPartial(data, rmin, rmax, deltar, lilnbarIn, enoneIn)
    dim = size(data, 1);
    nr = (rmax - rmin) / deltar + 1;
    result = zeros(nr, 1, "single");
    [xmin, xmax] = bounds(data(1, :), "all");
    [ymin, ymax] = bounds(data(2, :), "all");
    if dim == 3
        [zmin, zmax] = bounds(data(3, :), "all");
    end
    x0 = xmin + rmax;
    x1 = xmax - rmax;
    y0 = ymin + rmax;
    y1 = ymax - rmax;
    w1 = find(data(1, :) > x0 & data(1, :) < x1 & ...
              data(2, :) > y0 & data(2, :) < y1);
    nw1 = numel(w1);
    if nw1 == 0
        warning('gr3d.m: No particles found.');
    end
    rmin2 = rmin * rmin;
    rmax2 = rmax * rmax;
    npts = numel(data(1, :));
    one = ones(npts, 1, "single");
    if dim ~= 2
        vol = (zmax - zmin) * (xmax - xmin) * (ymax - ymin);
    else
        vol = (xmax - xmin) * (ymax - ymin);
    end
    lilnbar = lilnbarIn + npts / vol;
    enone = enoneIn + nw1;

    twopi = single(2 * 3.14159265358);
    rvec = single(0:nr - 1)' * deltar + rmin;
    normz = single(1) ./ (twopi .* rvec .* deltar);

    for i = 1:nw1
        d0 = data(:, w1(i));
        dd = d0 * one' - data;
        dis = sum(dd .* dd, 1);
        w2 = find(dis > rmin2 & dis < rmax2);
        nw2 = numel(w2);
        if nw2 > 0
            newdis = sqrt(dis(w2));
            edges = rmin:deltar:rmax + deltar;
            thehisto = histcounts(newdis, edges)'; % should be int32
            if dim == 3
                z0 = zmax - d0(3);
                z1 = d0(3) - zmin;
                % Numeric error below, in order of 1e-6
                normz = twopi .* rvec .* single(min(double(rvec), z0) + min(double(rvec), z1));
                normz = double(normz);
                normz(1) = 1;
                normz = 1 ./ normz;
                normz(1) = 0;
            end
            result = result + thehisto .* normz;
        end
    end
end
