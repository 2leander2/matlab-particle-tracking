function ssf = extractSsfKm(a, f, extent, varargin)
    p = inputParser;
    addParameter(p, 'subset', []);
    parse(p, varargin{:});
    subset = p.Results.subset;

    if ~isempty(subset)
        h = histogram(f(5, :), 50);
        l = h.BinEdges(1:end - 1) + diff(h.BinEdges) / 2;
        fitz = idlCall("gaussfit($1, $2, nterms=3)", false, false, l, h.Values);
        w = find(f(5, :) >= (1 - subset) * fitz(1) & f(5, :) <= (1 + subset) * fitz(1));
        fint = f(1:3, w);
    else
        fint = f(1:3, :);
    end

    m = max(a(:));
    if m > 255
        maxVal = 1024;
    else
        maxVal = 255;
    end

    fint = idlRound(fint - 1) + 1;

    ssf = zeros(extent(1), extent(2), extent(3), 'single');
    filteredSsf = ssf;
    ssfIntensity = ssf;

    for i = 1:size(fint, 2)
        xStart = max(1, fint(1, i) - floor(extent(1) / 2));
        xEnd = min(size(a, 1), fint(1, i) + floor(extent(1) / 2));
        yStart = max(1, fint(2, i) - floor(extent(2) / 2));
        yEnd = min(size(a, 2), fint(2, i) + floor(extent(2) / 2));
        zStart = max(1, fint(3, i) - floor(extent(3) / 2));
        zEnd = min(size(a, 3), fint(3, i) + floor(extent(3) / 2));
        cpi = single(a(xStart:xEnd, yStart:yEnd, zStart:zEnd));
        if max(cpi(:)) > 0
            ssf = ssf + cpi * maxVal / max(cpi(:));
        end
        ssfIntensity = ssfIntensity + cpi;
    end

    ssf = ssf / size(fint, 2);
    ssfIntensity = ssfIntensity / size(fint, 2);
end
