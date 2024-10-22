function r2 = lrsqd3d(extent, varargin)
    p = inputParser;
    addParameter(p, 'yRatio', 1);
    addParameter(p, 'zRatio', 1);
    parse(p, varargin{:});
    yRatio = p.Results.yRatio;
    zRatio = p.Results.zRatio;

    if (isscalar(extent))
        extent = zeros(3, 1, "int16") + extent;
    end

    x = extent(1);
    y = extent(2);
    z = extent(3);

    r2 = zeros(x, y, z, "single");
    xc = single(x - 1) / 2;
    yc = single(y - 1) / 2;
    zc = single(z - 1) / 2;

    yi = ones(y, 1, "single");
    xi = ones(y, 1, "single");

    xa = (single(0:x - 1)' - xc);
    xa = xa.^2;
    ya = (single(0:y - 1)' - yc) ./ yRatio;
    ya = ya.^2;
    za = (single(0:z - 1)' - zc) ./ zRatio;
    za = za.^2;

    for i = 1:z
        r2(:, :, i) = (xa * xi') + (yi * ya') + za(i);
    end
end