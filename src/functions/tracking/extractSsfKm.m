function ssf = extractSsfKm(a, f, extent, varargin)
% EXTRACTSSFKM Extracts estimate of SSF (Sphere Point Spread Function).
%
%   ssf = extractSsfKm(a, f, extent, 'subset', val)

    p = inputParser;
    addRequired(p, 'a');
    addRequired(p, 'f');
    addRequired(p, 'extent');
    addParameter(p, 'subset', []);
    parse(p, a, f, extent, varargin{:});
    
    subset = p.Results.subset;
    
    % Filter features if subset is defined
    if ~isempty(subset)
        % f(4,*) in IDL is brightness (5th row in MATLAB)
        brightness = f(5, :);
        
        % Gaussian fit to histogram (Simple mean/std approximation here)
        mu = mean(brightness);
        sig = std(brightness);
        
        % IDL used gaussfit. We approximate range:
        % fitz(1) is usually center (mu) in IDL gaussfit(x,y,params).
        % Wait, IDL gaussfit returns params. 
        % We will use [mu-subset*mu, mu+subset*mu] logic from IDL code?
        % IDL: f(4) ge (1-subset)*fitz(1) and ...
        % fitz(1) is the centroid.
        
        valid_indices = find(brightness >= (1-subset)*mu & brightness <= (1+subset)*mu);
        fint = f(1:3, valid_indices);
    else
        fint = f(1:3, :);
    end
    
    mx_a = max(a(:));
    if mx_a > 255
        max_val = 1024;
    else
        max_val = 255;
    end
    
    fint = round(fint);
    
    ssf = zeros(extent);
    ssf_intensity = zeros(extent);
    
    n_features = size(fint, 2);
    
    % Loop over features
    for i = 1:n_features
        % IDL: a[(fint[0,i]-floor(ext/2)):(fint[0,i]+floor(ext/2))...]
        % Assuming fint is 1-based index (center).
        
        cx = fint(1, i);
        cy = fint(2, i);
        cz = fint(3, i);
        
        hx = floor(extent(1)/2);
        hy = floor(extent(2)/2);
        hz = floor(extent(3)/2);
        
        x_rng = (cx - hx) : (cx + hx);
        y_rng = (cy - hy) : (cy + hy);
        z_rng = (cz - hz) : (cz + hz);
        
        % Bounds check before extraction to avoid error
        sz = size(a);
        if all(x_rng >= 1) && all(x_rng <= sz(1)) && ...
           all(y_rng >= 1) && all(y_rng <= sz(2)) && ...
           all(z_rng >= 1) && all(z_rng <= sz(3))
       
            cpi = double(a(x_rng, y_rng, z_rng));
            
            mx_cpi = max(cpi(:));
            if mx_cpi > 0
                ssf = ssf + cpi * (max_val / mx_cpi);
            end
            ssf_intensity = ssf_intensity + cpi;
        end
    end
    
    if n_features > 0
        ssf = ssf / n_features;
        % ssf_intensity = ssf_intensity / n_features;
    end
end