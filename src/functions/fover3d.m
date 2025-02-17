function output = fover3d(image, points, varargin)
    
    p = inputParser;
    addParameter(p, 'radius', 5);
    addParameter(p, 'scale', [1, 1, 2]);
    addParameter(p, 'bigflag', false);
    addParameter(p, 'rescale', false);
    addParameter(p, 'nodot', false);
    parse(p, varargin{:});

    radius = p.Results.radius;
    scale = p.Results.scale;
    bigflag = p.Results.bigflag;
    rescale = p.Results.rescale;
    nodot = p.Results.nodot;

    nc = size(colormap('default'), 1);
    if nc == 0
        error('fover3d.m: No default colormap available!');
    end
    red = (0:nc-1)';
    green = red;
    blue = red;
    green(nc-2:nc) = 0;
    red(nc-2) = 0;
    red(nc-1) = 128;
    red(nc) = 255;
    blue(nc-2) = 255;
    blue(nc-1) = 128;
    blue(nc) = 128;
    colormap([red, green, blue]/255);

    % Process image similar to IDL
    % output = uint8(single(mod(single(image) * single(0.98), nc - 5)) + single(floor(single(image) ./ single(nc - 5)) * single(256)));
    x = [257, -5, 128.7];
    output = idlByte(x);
    return;
    
    output = single(mod(single(image) * single(0.98), nc - 5)) + single(floor(single(image) ./ single(nc - 5)) * single(256));
    output = uint8(double(output));
    return;

    % Extract and process points
    x = points(1,:)'; % Note: MATLAB is 1-based indexing
    y = points(2,:)';
    z = points(3,:)';

    if rescale ~= false
        x = x * rescale(1);
        y = y * rescale(2);
        z = z * rescale(3);
    end

    if bigflag
        output = imresize(output, 2, 'nearest');
        x = x * 2;
        y = y * 2;
    end

    % Get dimensions
    [x2, y2, z2] = size(output);

    % Filter points within bounds (add 1 for MATLAB's 1-based indexing)
    valid = x >= 1 & x <= x2 & y >= 1 & y <= y2 & z >= 1 & z <= z2;
    x = x(valid);
    y = y(valid);
    z = z(valid);

    % Process each point
    for i = 1:length(x)
        minx = max(floor(x(i)-radius), 1);
        miny = max(floor(y(i)-radius), 1);
        minz = max(floor(z(i)-radius), 1);
        maxx = min(floor(x(i)+radius), x2);
        maxy = min(floor(y(i)+radius), y2);
        maxz = min(floor(z(i)+radius), z2);

        center = [x(i)-minx, y(i)-miny, z(i)-minz];
        subvolume = output(minx:maxx, miny:maxy, minz:maxz);
        
        % Call the focirc function (assumed to be implemented)
        blob = focirc(subvolume, 'scale', scale, 'center', center, 'radius', radius);

        % Color mapping similar to IDL version
        temp = max(center(3)-1, 1);
        temp = min(temp, size(blob,3)-1);
        blob(:,:,1:temp) = blob(:,:,1:temp) * (nc - 2);
        
        temp = min(center(3)+1, size(blob,3));
        temp = max(temp, 2);
        blob(:,:,temp:end) = blob(:,:,temp:end) * (nc - 1);
        
        centerSlice = blob(:,:,round(center(3)));
        blob(:,:,round(center(3))) = (centerSlice < 1) * (nc);

        % Update output using maximum values
        output(minx:maxx,miny:maxy,minz:maxz) = ...
            max(output(minx:maxx,miny:maxy,minz:maxz), blob);

        % Add dot if not disabled
        if ~nodot
            if (x(i) >= 2 && x(i) <= x2-1)
                output(floor(x(i))-1:floor(x(i))+1, floor(y(i)), floor(z(i))) = 0;
            end
            if (y(i) >= 2 && y(i) <= y2-1)
                output(floor(x(i)), floor(y(i))-1:floor(y(i))+1, floor(z(i))) = 0;
            end
        end
    end
end

function result = focirc(array, varargin)
    p = inputParser;
    addParameter(p, 'radius', 5);
    addParameter(p, 'scale', false);
    addParameter(p, 'center', false);
    parse(p, varargin{:});

    radius = p.Results.radius;
    scale = p.Results.scale;
    center = p.Results.center;
    
    s = size(array);
    result = zeros(size(array), 'like', array);
    
    if ndims(array) == 3
        sx = s(1);
        sy = s(2);
        sz = s(3);
        minsize = min([sx, sy, sz]);
        
        if ~isequal(center, false)
            cx = center(1); 
            cy = center(2);
            cz = center(3);
        else
            cx = (sx - 1) * 0.5;
            cy = (sy - 1) * 0.5;
            cz = (sz - 1) * 0.5;
        end
        
        if ~isempty(radius)
            irad = radius;
        else
            irad = minsize / 2;
        end
        irad = irad^2;
        
        if isequal(scale, false)
            scale = [1, 1, 1];
        end
        
        [X, Y, Z] = ndgrid(0:sx-1, 0:sy-1, 0:sz-1);
        
        X = (X - cx) * scale(1);
        Y = (Y - cy) * scale(2);
        Z = (Z - cz) * scale(3);
        
        dist2 = X.^2 + Y.^2 + Z.^2;
        
        result(dist2 <= irad) = 1;
    else
        warning('dimension of array is not 3, sorry!');
    end
end