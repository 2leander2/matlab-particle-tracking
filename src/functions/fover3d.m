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

    mask = zeros(size(image), 'like', image);
    
    for idx = 1:size(points,1)
        pt = points(idx, :);
        tempMask = focirc(mask, 'radius', radius, 'scale', scale, 'center', pt);
        
        if ~nodot
            mask = mask | tempMask;
        end
    end

    if rescale
        output = image;
        output(mask==1) = max(double(image(:)));
    else
        output = image;
        output(mask==1) = 1;
    end
    
    if bigflag
        se = strel('sphere', 1);
        maskBig = imdilate(mask, se);
        if rescale
            output(maskBig==1) = max(double(image(:)));
        else
            output(maskBig==1) = 1;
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