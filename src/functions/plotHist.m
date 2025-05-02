function data = plotHist(d, varargin)
    p = inputParser;
    addParameter(p, 'nterms', 0);
    addParameter(p, 'fit', false);
    addParameter(p, 'xrange', []);
    addParameter(p, 'binsize', []);
    addParameter(p, 'noplot', false);
    addParameter(p, 'oplot', false);
    addParameter(p, 'jitter', 0);
    addParameter(p, 'center', false);
    addParameter(p, 'log', false);
    parse(p, varargin{:});
    nterms = p.Results.nterms;
    doFit = p.Results.fit;
    xrange = p.Results.xrange;
    binsize = p.Results.binsize;
    noplot = p.Results.noplot;
    oplot = p.Results.oplot;
    jitter = p.Results.jitter;
    center = p.Results.center;
    doLog = p.Results.log;
    if doFit
        center = true;
    end
    if isempty(nterms) || nterms < 3 || nterms > 6
        nterms = 3;
    end
    d = single(d);
    n = numel(d);
    logn = single(log10(n));
    data = logn;
    dmin = min(d);
    dmax = max(d);

    % NUM ERR
    dmean = mean(d(:), 'omitnan');
    % NUM ERR
    dstd = std(d(:), 0, 'omitnan');
    % NUM ERR
    dmin = min([dmin, dmean - 6 * dstd]);
    % NUM ERR
    dmax = max([dmax, dmean + 4 * dstd]);
    if ~isempty(xrange)
        dmin = xrange(1);
        dmax = xrange(2);
        w = find(d >= dmin & d <= dmax);
        nd = sum(w);
        logn = log10(nd);
        dstd = std(d(w), 0, 'omitnan');
    end
    if isempty(binsize)
        binsize = dstd / logn;
        lb = log10(binsize);
        fp = lb - single(idlFix(lb));
        ip = idlFix(lb);
        if fp < 0
            fp = fp + 1;
            ip = ip - 1;
        end
        coeff = 10^fp;
        if coeff < 2
            fp = 0;
        elseif coeff >= 2 && coeff < 5
            fp = log10(2);
        else
            fp = log10(5);
        end
        binsize = 10^(single(ip + fp));
    end
    mbin = single(idlLong(dmin / binsize));
    if mbin < 0
        mbin = mbin - 1;
    end
    dmin = mbin * binsize;
    if center && isempty(xrange)
        xrange = [dmin, dmax];
    end
    edges = dmin - (binsize * jitter):binsize:(dmax + binsize * jitter + binsize);
    h = histcounts(d, edges);
    h = [h, 0];
    np = numel(h);
    x = (0:np) * binsize + dmin - binsize * jitter;
    if ~center
        w = find(h > 0);
        if ~isempty(w)
            lowv = max(w(1) - 1, 1);
            hiv = min(w(end) + 1, np);
            h = h(lowv:hiv);
            x = x(lowv:hiv);
        end
    end
    coff = [];
    if ~noplot
        if oplot
            hold on;
            if doLog
                hw = h(h > 0);
                xw = x(h > 0);
                semilogy(xw, hw, '.-');
            else
                plot(x, h, '.-');
            end
        else
            if doLog
                hw = h(h > 0);
                xw = x(h > 0);
                semilogy(xw, hw, '.-');
            else
                plot(x, h, '.-');
            end
        end
    end
    data = [x(:), h(:)];
    if doFit
        [ft, c] = gaussfit(x(:), h(:), nterms);
        coff = c;
        data = [x(:), h(:), ft(:)];
        if ~noplot
            hold on;
            plot(x, ft, '--');
            yl = ylim;
            dy = yl(2) - yl(1);
            xl = xlim;
            dx = xl(2) - xl(1);
            yy = yl(1);
            xx = xl(1);
            if doLog
                t1 = 10^(yy + dy * 0.90);
                t2 = 10^(yy + dy * 0.85);
                t3 = 10^(yy + dy * 0.80);
                text(xx + dx * 0.15, t1, ["Height = " num2str(c(1), '%g')], ...
                     'HorizontalAlignment', 'center');
                text(xx + dx * 0.15, t2, ["Offset = " num2str(c(2), '%g')], ...
                     'HorizontalAlignment', 'center');
                text(xx + dx * 0.15, t3, ["Sigma = " num2str(c(3), '%g')], ...
                     'HorizontalAlignment', 'center');
                if nterms > 3
                    t4 = 10^(yy + dy * 0.75);
                    text(xx + dx * 0.15, t4, "Polynomial:", 'HorizontalAlignment', 'center');
                    t5 = 10^(yy + dy * 0.70);
                    text(xx + dx * 0.15, t5, num2str(c(4), '%g'), 'HorizontalAlignment', 'center');
                    if nterms > 4
                        t6 = 10^(yy + dy * 0.65);
                        text(xx + dx * 0.15, t6, "+ " + num2str(c(5), '%g') + " x", ...
                             'HorizontalAlignment', 'center');
                        if nterms > 5
                            t7 = 10^(yy + dy * 0.60);
                            text(xx + dx * 0.15, t7, "+ " + num2str(c(6), '%g') + " x^2", ...
                                 'HorizontalAlignment', 'center');
                        end
                    end
                end
            else
                t1 = yy + dy * 0.90;
                t2 = yy + dy * 0.85;
                t3 = yy + dy * 0.80;
                text(xx + dx * 0.15, t1, ["Height = " num2str(c(1), '%g')], ...
                     'HorizontalAlignment', 'center');
                text(xx + dx * 0.15, t2, ["Offset = " num2str(c(2), '%g')], ...
                     'HorizontalAlignment', 'center');
                text(xx + dx * 0.15, t3, ["Sigma = " num2str(c(3), '%g')], ...
                     'HorizontalAlignment', 'center');
                if nterms > 3
                    t4 = yy + dy * 0.75;
                    text(xx + dx * 0.15, t4, "Polynomial:", 'HorizontalAlignment', 'center');
                    t5 = yy + dy * 0.70;
                    text(xx + dx * 0.15, t5, num2str(c(4), '%g'), 'HorizontalAlignment', 'center');
                    if nterms > 4
                        t6 = yy + dy * 0.65;
                        text(xx + dx * 0.15, t6, "+ " + num2str(c(5), '%g') + " x", ...
                             'HorizontalAlignment', 'center');
                        if nterms > 5
                            t7 = yy + dy * 0.60;
                            text(xx + dx * 0.15, t7, "+ " + num2str(c(6), '%g') + " x^2", ...
                                 'HorizontalAlignment', 'center');
                        end
                    end
                end
            end
        end
    end

    function [ft, coff] = gaussfit(x, y, nterms)
        coff = zeros(nterms, 1);
        mx = max(y);
        idx = find(y == mx, 1);
        coff(1) = mx;
        coff(2) = x(idx);
        coff(3) = (max(x) - min(x)) / 10;
        if nterms > 3
            for i = 4:nterms
                coff(i) = 0;
            end
        end
        opt = optimoptions('lsqcurvefit', 'Display', 'off');
        coff = lsqcurvefit(@model, coff, x, y, [], [], opt);
        ft = model(coff, x);

        function yy = model(c, xx)
            yy = c(1) * exp(-((xx - c(2)).^2) ./ (2 * c(3)^2));
            if numel(c) > 3
                pc = 0;
                for k = 4:numel(c)
                    pc = pc + c(k) * (xx.^(k - 4));
                end
                yy = yy + pc;
            end
        end

    end

end
