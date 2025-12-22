function [y, dy] = polint(xa, ya, x)
% POLINT Polynomial interpolation using Neville's algorithm.
%   [y, dy] = polint(xa, ya, x)
%
%   xa, ya: Input coordinate vectors (must be distinct).
%   x:      Point at which to interpolate.
%   y:      Interpolated value.
%   dy:     Error estimate.

    n = length(xa);
    if length(ya) ~= n
        error('POLINT: Input X and Y vectors must have same number of elements');
    end
    
    c = ya;
    d = ya;
    
    % Find closest observation
    [~, ns] = min(abs(x - xa)); 
    % ns is 1-based index
    
    y = ya(ns);
    ns = ns - 1;
    
    for m = 1:(n-1)
        % IDL loops 1 to n-1. 
        % Arrays are updated in place.
        
        % Calculate C and D
        % Note: indices in IDL code [0:n-m-1] map to 1:n-m in MATLAB
        
        ho = xa(1:n-m) - x;
        hp = xa((1:n-m) + m) - x;
        
        w = c(2:n-m+1) - d(1:n-m);
        
        den = ho - hp;
        if any(den == 0)
            error('POLINT: All input X vector values must be distinct');
        end
        
        den = w ./ den;
        d(1:n-m) = hp .* den;
        c(1:n-m) = ho .* den;
        
        if (2*ns < (n - m - 1)) % Note: 0-based index logic in condition? 
            % IDL: if ( 2*ns LT n-m-1 )
            % ns in IDL tracks index of closest.
            % We decremented ns at start.
            
            dy = c(ns + 1 + 1); % +1 for 1-based MATLAB
        else
            dy = d(ns + 1);
            ns = ns - 1;
        end
        
        y = y + dy;
    end
end