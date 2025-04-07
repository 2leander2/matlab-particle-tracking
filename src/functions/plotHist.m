function out = plotHist(d, coff, varargin)
    p = inputParser;
    addParameter(p, 'nterms', []);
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
    fitFlag = p.Results.fit;
    xrange = p.Results.xrange;
    binsize = p.Results.binsize;
    noplot = p.Results.noplot;
    oplot = p.Results.oplot;
    jitter = p.Results.jitter;
    centerFlag = p.Results.center;
    logFlag = p.Results.log;
    if fitFlag, centerFlag = true; end
    if isempty(p.Results.jitter), jitter = 0; end
    if ~isempty(nterms)
        if nterms < 3 || nterms > 6
            disp('Resetting nterms to 6.  nterms must be 3, 4, 5, or 6!  See gaussfit.')
            nterms = 6;
        end
    else
        nterms = 3;
    end
    d = double(d);
    n = numel(d);
    logn = log10(n);
    mn = min(d(:));
    mx = max(d(:));
    mVal = mean(d(~isnan(d)));
    stdev = std(d(~isnan(d)));
    mn = min([mn, mVal - 6*stdev]);
    mx = max([mx, mVal + 4*stdev]);
    if ~isempty(xrange)
        mn = xrange(1);
        mx = xrange(2);
        idx = d >= mn & d <= mx;
        logn = log10(sum(idx));
        stdev = std(d(idx));
    end
    if isempty(binsize)
        binsize = stdev / logn;
        logbin = log10(binsize);
        ip = floor(logbin);
        fp = logbin - ip;
        if fp < 0, fp = fp + 1; ip = ip - 1; end
        coeff = 10^fp;
        if coeff < 2
            fp = 0;
        elseif coeff >= 2 && coeff < 5
            fp = log10(2);
        elseif coeff >= 5
            fp = log10(5);
        end
        binsize = 10^(ip+fp);
    end
    minbin = floor(mn/binsize);
    if minbin < 0, minbin = minbin - 1; end
    mn = minbin * binsize;
    if centerFlag && isempty(xrange)
        xrange = [mn, mx];
    end
    edges = (mn - binsize*jitter):binsize:(mx + binsize*jitter);
    h = histcounts(d, edges);
    h = [h, 0];
    np = numel(h);
    x = ((0:np-1)' * binsize) + mn - (binsize*jitter);
    if ~centerFlag
        idx = find(h > 0);
        if ~isempty(idx)
            st = max(idx(1)-1,1);
            en = min(idx(end)+1, np);
            h = h(st:en);
            x = x(st:en);
        end
    end
    if ~noplot
        if oplot
            hold on
            plot(x, h, 'o')
        else
            idxn = find(h > 0);
            if ~isempty(xrange)
                if logFlag
                    semilogy(x(idxn), h(idxn), 'd')
                    xlim(xrange)
                else
                    plot(x, h, 'o')
                    xlim(xrange)
                end
            else
                if logFlag
                    semilogy(x(idxn), h(idxn), 'd')
                else
                    plot(x, h, 'o')
                end
            end
        end
    end
    out = [x, h];
    if fitFlag
        ft = gaussfit(x, h, coff, 'nterms', nterms);
        out = [x, h, ft];
        if ~noplot
            hold on
            plot(x, ft, '--')
            ax = axis;
            dx = ax(2)-ax(1);
            dy = ax(4)-ax(3);
            xx = ax(1);
            yy = ax(3);
            if logFlag
                text(xx + dx*0.15, 10^(yy + dy*0.90), ['Height = ', num2str(coff(1),9)], 'HorizontalAlignment', 'center')
                text(xx + dx*0.15, 10^(yy + dy*0.85), ['Offset = ', num2str(coff(2),9)], 'HorizontalAlignment', 'center')
                text(xx + dx*0.15, 10^(yy + dy*0.80), ['Sigma = ', num2str(coff(3),9)], 'HorizontalAlignment', 'center')
                if nterms > 3
                    text(xx + dx*0.15, 10^(yy + dy*0.75), 'Polynomial:', 'HorizontalAlignment', 'center')
                    text(xx + dx*0.15, 10^(yy + dy*0.70), num2str(coff(4),10), 'HorizontalAlignment', 'center')
                    if nterms > 4
                        text(xx + dx*0.15, 10^(yy + dy*0.65), ['+ ', num2str(coff(5),9), ' x'], 'HorizontalAlignment', 'center')
                        if nterms > 5
                            text(xx + dx*0.15, 10^(yy + dy*0.60), ['+ ', num2str(coff(6),10), ' x^2'], 'HorizontalAlignment', 'center')
                        end
                    end
                end
            else
                text(xx + dx*0.15, yy + dy*0.90, ['Height = ', num2str(coff(1),9)], 'HorizontalAlignment', 'center')
                text(xx + dx*0.15, yy + dy*0.85, ['Offset = ', num2str(coff(2),9)], 'HorizontalAlignment', 'center')
                text(xx + dx*0.15, yy + dy*0.80, ['Sigma = ', num2str(coff(3),9)], 'HorizontalAlignment', 'center')
                if nterms > 3
                    text(xx + dx*0.15, yy + dy*0.75, 'Polynomial:', 'HorizontalAlignment', 'center')
                    text(xx + dx*0.15, yy + dy*0.70, num2str(coff(4),10), 'HorizontalAlignment', 'center')
                    if nterms > 4
                        text(xx + dx*0.15, yy + dy*0.65, ['+ ', num2str(coff(5),9), ' x'], 'HorizontalAlignment', 'center')
                        if nterms > 5
                            text(xx + dx*0.15, yy + dy*0.60, ['+ ', num2str(coff(6),10), ' x^2'], 'HorizontalAlignment', 'center')
                        end
                    end
                end
            end
        end
    end