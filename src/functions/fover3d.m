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

end

function result = focirc(array, varargin)
    % 1:1 conversion from IDL to MATLAB for lines 43..76 of fover3d.pro
    % returns an array, size equal to "array" variable, with value 1
    % everywhere within a 'sphere' whose radius is set or defaults to half
    % the min dimension. 'scale' can squash the sphere along any axis.
    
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
    
    % Checks if 3D
    if ndims(array) == 3
        sx = s(1);
        sy = s(2);
        sz = s(3);
        minsize = min([sx, sy, sz]);
        
        cx = (sx - 1) * 0.5;
        cy = (sy - 1) * 0.5;
        cz = (sz - 1) * 0.5;
        
        if ~isequal(center, false)
            % x=1,y=2,z=3 in MATLAB indexing
            cx = center(1); 
            cy = center(2);
            cz = center(3);
        end
        
        if ~isempty(radius)
            irad = radius;
        else
            irad = minsize / 2;
        end
        irad = irad * irad; % square of radius
        
        for i = 1:sz
            rad1 = (cz - (i - 1))^2;
            if ~isequal(scale, false)
                rad1 = rad1 * (scale(3)^2);
            end
            for j = 1:sy
                rad2 = rad1 + (cy - (j - 1))^2;
                if ~isequal(scale, false)
                    rad2 = rad1 + ((cy - (j - 1))^2 * (scale(2)^2));
                end
                for k = 1:sx
                    rad3 = rad2 + (cx - (k - 1))^2;
                    if ~isequal(scale, false)
                        rad3 = rad2 + ((cx - (k - 1))^2 * (scale(1)^2));
                    end
                    if rad3 <= irad
                        result(k, j, i) = 1;
                    end
                end
            end
        end
    else
        warning('dimension of array is not 3, sorry!');
    end
end