function features = locate(bpassed, varargin)
    pythonInit();

    p = inputParser;
    addParameter(p, 'diameter', []);
    addParameter(p, 'separation', []);
    parse(p, varargin{:});

    diameter = p.Results.diameter;
    separation = p.Results.separation;

    % --- 1. Process Diameter (ensure odd integers) ---
    if ~isempty(diameter)
        diameter = ceil(diameter);
        
        % Ensure odd (works on both scalars and vectors element-wise)
        isEven = mod(diameter, 2) == 0;
        diameter(isEven) = diameter(isEven) + 1;
        
        % Prepare diameter for Python
        if isscalar(diameter)
            % If scalar, convert strictly to Python int
            py_diameter = py.int(diameter);
        else
            % If vector (for anisotropic 3D tracking), convert to Python tuple of ints
            % py.int cannot handle arrays, so we convert via cell array of int32s
            d_cell = num2cell(int32(diameter)); 
            py_diameter = py.tuple(d_cell);
        end
    else
        error('Diameter is required.');
    end

    % --- 2. Process Separation ---
    if isempty(separation)
        % If empty, allow trackpy to use its default (None)
        py_separation = py.None;
    elseif isscalar(separation)
        py_separation = separation;
    else
        % If separation is a vector, convert to Python tuple
        py_separation = py.tuple(separation);
    end

    % --- 3. Call Trackpy ---
    % Convert image to numpy array
    bpassed(bpassed < 0) = 0;
    bpassed = py.numpy.array(permute(bpassed, [3, 2, 1]));
    
    features = py.trackpy.locate(bpassed, ...
        pyargs(...
        'diameter', py_diameter, ...
        'separation', py_separation, ...
        'preprocess', false, ...
        'minmass', 0, ...
        'percentile', 0 ...
        ));
    
    features = single(features.values)';

    % Swap x and z to convert from Python (z,y,x) to MATLAB (x,y,z)
    if ~isempty(features)
        features([1, 3], :) = features([3, 1], :);
    end
end