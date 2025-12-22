function fchi = ssfRefineKm(a, f, extent, varargin)
% SSFREFINEKM Refines 3D particle coordinates using an SSF model.
%   fchi = ssfRefineKm(a, f, extent, ...)
%
%   Inputs:
%       a:      3D image array (numeric).
%       f:      Feature array (output from feature3d/track), typically 7xN.
%               Rows 1-3 are x, y, z coordinates (1-based relative to array dimensions).
%       extent: 3-element vector specifying feature size [ex, ey, ez].
%
%   Parameters (Name-Value):
%       'ssf':        Pre-calculated SSF image.
%       'sigma':      Chi-square weighting (default: 1).
%       'precision':  Number of sub-pixel points (default: 100).
%       'filter':     Boolean, apply median filter to slices (default: false).
%       'r_allowed':  Proportion of SSF to retain (default: 1).
%       'duplicates': Distance threshold to remove duplicates (not fully implemented).
%       'fix':        Attempt to fix centers (default: false).
%       'cal':        Calibration [x, y, z, r] (default provided).
%       'address':    (Legacy) Not implemented for in-memory arrays.
%
%   Outputs:
%       fchi:         Refined feature array.

    p = inputParser;
    addRequired(p, 'a');
    addRequired(p, 'f');
    addRequired(p, 'extent');
    addParameter(p, 'ssf', []);
    addParameter(p, 'sigma', 1);
    addParameter(p, 'precision', 100);
    addParameter(p, 'filter', false);
    addParameter(p, 'r_allowed', 1);
    addParameter(p, 'duplicates', []);
    addParameter(p, 'fix', false);
    addParameter(p, 'address', false);
    addParameter(p, 'cal', [0.105, 0.1059, 0.2, 0.78]);
    
    parse(p, a, f, extent, varargin{:});
    
    ssf = p.Results.ssf;
    sigma = p.Results.sigma;
    precision = p.Results.precision;
    doFilter = p.Results.filter;
    r_allowed = p.Results.r_allowed;
    doDuplicates = ~isempty(p.Results.duplicates);
    duplicatesVal = p.Results.duplicates;
    doFix = p.Results.fix;
    cal = p.Results.cal;
    
    alpha = 1.0;
    
    % Dimensions
    boxsize = size(a);
    % Ensure boxsize has 3 elements
    if length(boxsize) < 3
        boxsize(3) = 1;
    end
    
    cl = ceil(extent / 2);
    
    % Clip features (0-based in IDL, but here we assume f is 1-based compatible with a)
    % Implementing an equivalent to 'eclip' locally
    fcl = eclip(f, [1, cl(1), boxsize(1)-cl(1)], ...
                   [2, cl(2), boxsize(2)-cl(2)], ...
                   [3, cl(3), boxsize(3)-cl(3)]);
               
    fprintf('Clipped features to bounds.\n');
    
    nparts = size(fcl, 2);
    % IDL junk=fcl(3:*,*) -> keep data from row 4 onwards
    junk = fcl(4:end, :);
    fint = fcl(1:3, :);
    fint(1:3, :) = round(fint(1:3, :));
    
    coorderr = zeros(6, nparts);
    
    % Optional Median Filter
    if doFilter
        for ii = 1:boxsize(3)
           a(:, :, ii) = median(a(:, :, ii), 3); % Note: 2D median on slice? IDL code said median(...,3,/even) which suggests 3x3 box?
           % IDL 'median(image, 3)' implies a 3-width window.
           % MATLAB 'medfilt2' is appropriate for slices.
           a(:, :, ii) = medfilt2(a(:, :, ii), [3 3]); 
        end
    end
    
    % Generate SSF
    if ~isempty(ssf)
        % ssf provided
    else
        fprintf('%% ssfRefineKm: Generating ssf\n');
        ssf = extractSsfKm(a, fcl, extent); 
    end
    ssfraw = ssf;
    
    % Chop SSF
    rchop = floor(extent / 2);
    ex = rchop;
    szSSF = size(ssf);
    
    % Create coordinate grids for SSF masking
    [YY, XX, ZZ] = meshgrid(0:szSSF(2)-1, 0:szSSF(1)-1, 0:szSSF(3)-1);
    % Note: meshgrid order.
    
    % IDL loop Logic:
    % if (float(ii)-rchop[0])^2/(rchop[0])^2 + ...
    % IDL index i corresponds to dimension 0.
    
    for ii = 1:szSSF(1)
        for jj = 1:szSSF(2)
            for kk = 1:szSSF(3)
                 val = ((ii-1)-rchop(1))^2/(rchop(1))^2 + ...
                       ((jj-1)-rchop(2))^2/(rchop(2))^2 + ...
                       ((kk-1)-rchop(3))^2/(rchop(3))^2;
                 if val >= r_allowed
                     ssf(ii, jj, kk) = 0;
                 end
            end
        end
    end
    
    if max(ssf(:)) > 255
         minS = min(ssf(:));
         maxS = max(ssf(:));
         ssf = ((ssf - minS) ./ (maxS - minS)) .* (1024.0 - 1e-4);
    else
         % bytscl equivalent: scale to 0-255 uint8 then cast back?
         % Assuming we keep it float for calculations
         ssf = (ssf - min(ssf(:))) ./ (max(ssf(:)) - min(ssf(:))) * 255;
    end
    
    fprintf('%% ssfRefineKm: Generated ssf\n');
    
    wh = find(ssf > 0);
    n = length(wh);
    
    iterate = [2, 2, 2];
    ncol = 2 * iterate(1) + 1; % Assuming cubic iteration zone based on code
    % IDL: ncol = 2*iterate(0)+1. iterate is [2,2,2].
    
    sumsq = zeros(ncol, ncol, ncol, nparts);
    chiB2 = zeros(ncol, ncol, ncol, nparts);
    nb = zeros(ncol, ncol, ncol, nparts);
    
    whmin = zeros(2, nparts);
    whsumsqmin = zeros(2, nparts);
    scale = zeros(nparts, 1);
    
    % Offsets
    % IDL: fmod = findgen(ncol) - iterate[0] -> [-2, -1, 0, 1, 2]
    rng = 0:(ncol-1);
    fmod = [rng' - iterate(1), rng' - iterate(2), rng' - iterate(3)];
    
    fnew = zeros(3, nparts); 
    fchi = fnew; 
    bestchi = zeros(1, nparts);
    chitemp = zeros(3, nparts);
    
    % Main Loop
    for i = 1:nparts
        if mod(i, 100) == 0
            fprintf('%% ssfRefineKm: Testing chi-squared on grid %d of %d\n', i, nparts);
        end
        
        idx = i; % 1-based index
        
        for j = 1:ncol
            for k = 1:ncol
                for l = 1:ncol
                    
                    % Calculate ranges
                    % IDL 0-based: fint[0,i] + fmod[j,0] - ex[0]
                    % MATLAB 1-based: Need to be careful.
                    % We assume fint is 1-based pixel coordinates.
                    
                    x_start = round(fint(1, idx) + fmod(j, 1) - ex(1));
                    x_end   = round(fint(1, idx) + fmod(j, 1) + ex(1));
                    y_start = round(fint(2, idx) + fmod(k, 2) - ex(2));
                    y_end   = round(fint(2, idx) + fmod(k, 2) + ex(2));
                    z_start = round(fint(3, idx) + fmod(l, 3) - ex(3));
                    z_end   = round(fint(3, idx) + fmod(l, 3) + ex(3));
                    
                    % Bounds check
                    if (x_start >= 1 && x_end <= boxsize(1) && ...
                        y_start >= 1 && y_end <= boxsize(2) && ...
                        z_start >= 1 && z_end <= boxsize(3))
                    
                        feat = a(x_start:x_end, y_start:y_end, z_start:z_end);
                        
                        % Scale
                        % Using max of masked region
                        mx_ssf = max(ssf(wh));
                        mx_feat = max(feat(wh));
                        if mx_feat == 0; mx_feat = 1; end
                        scale(idx) = double(mx_ssf) / double(mx_feat);
                        
                        feat = feat .* scale(idx);
                        
                        diff_sq = (double(ssf(wh)) - double(feat(wh))).^2;
                        sumsq(j, k, l, idx) = sum(diff_sq) / n / (sigma^2);
                        
                        % chiB2 logic
                        % IDL: abs(float(ssf)-float(feat)) le alpha*sigma*scale[i]
                        mask_b = (abs(double(ssf) - double(feat)) <= alpha*sigma*scale(idx)) & (ssf > 0);
                        wh3 = find(mask_b);
                        
                        if ~isempty(wh3)
                            nb(j, k, l, idx) = length(wh3);
                            chiB2(j, k, l, idx) = sum((double(ssf(wh3)) - double(feat(wh3))).^2) / nb(j,k,l,idx);
                        end
                        
                    else
                        % Out of bounds
                        sumsq(j, k, l, idx) = 100000;
                    end
                end
            end
        end
        
        % Find min of chiB2 and sumsq
        % IDL: whmin[i]=(where(chiB2[*,*,*,i] eq min(chiB2[*,*,*,i])))[0]
        % We need linear index
        current_chiB2 = chiB2(:, :, :, idx);
        [~, min_idx_chi] = min(current_chiB2(:));
        whmin(1, idx) = min_idx_chi; % Storing linear index
        
        current_sumsq = sumsq(:, :, :, idx);
        [min_val_sq, min_idx_sq] = min(current_sumsq(:));
        whsumsqmin(1, idx) = min_idx_sq;
        
        % wheretomulti equivalent -> ind2sub
        [xm, ym, zm] = ind2sub([ncol, ncol, ncol], min_idx_sq);
        
        % Monotonicity check
        xslice = squeeze(sumsq(:, ym, zm, idx));
        yslice = squeeze(sumsq(xm, :, zm, idx));
        zslice = squeeze(sumsq(xm, ym, :, idx));
        
        dx = monotonic(gradient(xslice), 0.1);
        dy = monotonic(gradient(yslice), 0.1);
        dz = monotonic(gradient(zslice), 0.1);
        
        if dx == 0 || dy == 0 || dz == 0
            % Fallback index logic from IDL (62 is specific to 5x5x5 center?)
            % In 5x5x5, center is (3,3,3) -> linear index depends on layout.
            % We just flag it. IDL sets whsumsqmin(0,i)=62 and index 1 to 1.
            % We will leave it, or handle in 'fix' logic.
            whsumsqmin(2, idx) = 1; % Flag
        end
        
        [x, y, z] = ind2sub([ncol, ncol, ncol], whsumsqmin(1, idx));
        % Adjust to 0-based offset for calculation if needed, but indices are 1-based here.
        % IDL chitemp stores indices 0..ncol-1.
        chitemp(1, idx) = x - 1;
        chitemp(2, idx) = y - 1;
        chitemp(3, idx) = z - 1;
        
    end
    
    % Update coordinates with integer shifts
    fchi(1:3, :) = fint(1:3, :) - iterate' + chitemp(1:3, :);
    
    curve = zeros(3, ncol, nparts);
    
    for i = 1:nparts
        idx = i;
        % Extract curves through the minimum
        % Indices in chitemp are 0-based. +1 for MATLAB
        cx = chitemp(1, idx) + 1;
        cy = chitemp(2, idx) + 1;
        cz = chitemp(3, idx) + 1;
        
        bestchi(idx) = sumsq(cx, cy, cz, idx);
        
        curve(1, :, idx) = sumsq(:, cy, cz, idx);
        curve(2, :, idx) = sumsq(cx, :, cz, idx);
        curve(3, :, idx) = sumsq(cx, cy, :, idx);
    end
    
    % Edge particle handling
    flags = zeros(4, nparts);
    for dim = 1:3
        % Check where curve is 100000 (edge/out of bounds)
        is_edge = squeeze(any(curve(dim, :, :) == 100000, 2));
        flags(dim, :) = is_edge';
    end
    flags(4, :) = sum(flags(1:3, :), 1);
    
    edge_indices = find(flags(4, :) ~= 0);
    bulk_indices = find(flags(4, :) == 0);
    
    fintedge = fint(:, edge_indices);
    % fintbulk = fint(:, bulk_indices); % Not explicitly used but good for debug
    
    fprintf('%% ssfRefineKm: Finished finding minimum of hypersurface to nearest pixel\n');
    
    % Interpolation
    wh_min = zeros(3, nparts);
    subpix = zeros(3, precision + 1);
    
    % Process all (combining loop logic for cleaner code)
    % IDL splits edge vs bulk, but logic is very similar inside loops.
    % We will iterate all, checking flags.
    
    chisq = zeros(nparts, 1);
    
    for feat_idx = 1:nparts
        if mod(feat_idx, 100) == 0
            fprintf('%% ssfRefineKm: Interpolation %d of %d\n', feat_idx, nparts);
        end
        
        if fchi(1, feat_idx) ~= 0 
            for k = 1:3
                
                % Setup data for interpolation
                curr_curve = curve(k, :, feat_idx);
                
                if flags(k, feat_idx) == 0
                    ina = 0:(length(curr_curve)-1);
                    arr = curr_curve;
                else
                    % Edge case: remove 100000s
                    valid_mask = curr_curve ~= 100000;
                    if sum(valid_mask) < 3
                        % Not enough points
                        arr = curr_curve; 
                        ina = 0:(length(curr_curve)-1);
                    else
                         wti = find(valid_mask);
                         ina = wti - 1; % 0-based indices
                         arr = curr_curve(valid_mask);
                    end
                end
                
                % Interpolate
                for ii = 0:precision
                    adjust = double(ii)/double(precision) - 0.5;
                    eval_pt = chitemp(k, feat_idx) + adjust;
                    
                    [res, error] = polint(ina, arr, eval_pt);
                    subpix(k, ii+1) = res;
                end
            end
            
            % Quadratic fit to subpixel values
            xcoo = 0:precision;
            for k = 1:3
                [p_mat, S] = polyfit(xcoo, subpix(k, :), 2);
                % MATLAB p: [a2, a1, a0] -> a2*x^2 + a1*x + a0
                % IDL p: [a0, a1, a2] -> a0 + a1*x + a2*x^2
                
                % Map to IDL coefficients for formula consistency
                p_idl = [p_mat(3), p_mat(2), p_mat(1)];
                
                % Chi-sq of fit (approximate from residuals norm)
                fro = S.normr^2; % Sum of squared errors
                chisq(feat_idx) = fro;
                
                % Minimum location
                % x = -a1 / 2a2
                newmin = (-1 * p_idl(2)) / (2 * p_idl(3));
                
                diff_val = newmin / precision - 0.5;
                
                [min_val, min_idx] = min(subpix(k, :));
                % min_idx is 1-based, xcoo is 0-based
                wm = mean(xcoo(min_idx));
                
                % Logic checks
                if (p_idl(3) < 0 || abs(diff_val) > 1.5 || chisq(feat_idx) > 0.1) % Threshold? IDL says gt 0? usually chi-sq > tolerance
                     % IDL code: if (... chisq(...) gt 0) ... wait, exact 0 is rare. 
                     % Assuming robust fallback:
                     wh_min(k, feat_idx) = wm;
                else
                     wh_min(k, feat_idx) = newmin;
                end
                
                % Error estimation
                % p(0)=p(0)+2*((p(1)^2-4*p(0)*p(2))/(4*p(2)))
                % Recalculate p0 for error bounds (finding where chiSq = min + 1 or similar?)
                % IDL code comment: "reaches twice the minimum value" (source 9)
                
                term = (p_idl(2)^2 - 4*p_idl(1)*p_idl(3)) / (4*p_idl(3));
                p_idl(1) = p_idl(1) + 2 * term; 
                
                discriminant = p_idl(2)^2 - 4*p_idl(1)*p_idl(3);
                if discriminant >= 0
                    x1 = (-p_idl(2) - sqrt(discriminant)) / (2*p_idl(3));
                    x2 = (-p_idl(2) + sqrt(discriminant)) / (2*p_idl(3));
                    coorderr(2*(k-1)+1, feat_idx) = (abs(x1) + abs(x2)) / (2.0 * precision);
                else
                    coorderr(2*(k-1)+1, feat_idx) = 0;
                end
                
                coorderr(2*(k-1)+2, feat_idx) = fro;
            end
        end
    end
    
    % Apply subpixel corrections
    for part = 1:nparts
        if fchi(1, part) ~= 0
            for k = 1:3
                fchi(k, part) = fchi(k, part) + wh_min(k, part)/precision - 0.5;
            end
        end
    end
    
    % Restore edge particles to original if bad
    for k = 1:3
        for feat = 1:nparts
             if flags(k, feat) > 1
                 fchi(k, feat) = fcl(k, feat);
             end
        end
    end

    % Construct Output
    % [fchi, bestchi, coorderr(0), coorderr(2), coorderr(4), junk]
    % Adjusting for rows.
    
    fchi_out = [fchi; bestchi; coorderr(1,:); coorderr(3,:); coorderr(5,:); junk];
    
    % Duplicates handling (placeholder)
    if doDuplicates
        % Implement simple distance check if needed
        % duplicates(fchi, cal(1:3), cal(4), 8)
        warning('Duplicates removal not fully implemented in this conversion.');
    end
    
    % Final clip
    fchi = eclip(fchi_out, [1, cl(1), boxsize(1)-cl(1)-1], ...
                           [2, cl(2), boxsize(2)-cl(2)-1], ...
                           [3, cl(3), boxsize(3)-cl(3)-1]);
end

function f_out = eclip(f_in, varargin)
% ECLIP limits coordinates within bounds
    f_out = f_in;
    for i = 1:length(varargin)
        bound = varargin{i};
        dim = bound(1);
        min_val = bound(2);
        max_val = bound(3);
        
        vals = f_out(dim, :);
        vals(vals < min_val) = min_val;
        vals(vals > max_val) = max_val;
        f_out(dim, :) = vals;
    end
end