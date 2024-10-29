;+
; :Returns: any
;
; :Arguments:
;   image: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;   diameter: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;
; :Keywords:
;   masscut: bidirectional, optional, any
;     Placeholder docs for argument, keyword, or property
;   separation: bidirectional, optional, any
;     Placeholder docs for argument, keyword, or property
;   threshold: bidirectional, optional, any
;     Placeholder docs for argument, keyword, or property
;
;-
function feature3d, image, diameter, separation = separation, masscut = masscut, threshold = threshold
    compile_opt idl2

    if not keyword_set(masscut) then masscut = 0
    if keyword_set(threshold) then $
        if threshold le 0 or threshold ge 0.9 then $
            message, 'Threshold value must be between 0.0 and 0.9!'

    if n_params() eq 1 then message, 'User must supply a feature diameter!'

    ; make extents be the smallest odd integers bigger than diameter
    if n_elements(diameter) eq 1 then diameter = fltarr(3) + diameter
    extent = fix(diameter) + 1
    extent = extent + (extent + 1) mod 2

    sz = size(image)
    nx = sz[1]
    ny = sz[2]
    nz = sz[3]
    if not keyword_set(separation) then sep = diameter - 1 $
    else sep = float(separation)
    if n_elements(sep) eq 1 then sep = fltarr(3) + sep

    ; Put a border around the image to prevent mask out-of-bounds
    
    a = fltarr(nx + extent[0], ny + extent[1], nz + extent[2])
    for i = 0, nz - 1 do $ ; do as a loop to reduce memory piggage
        a[extent[0] / 2 : (extent[0] / 2) + nx - 1, extent[1] / 2 : (extent[1] / 2) + ny - 1, $
        extent[2] / 2 + i] = float(image[*, *, i])
    return, a    
    nx = nx + extent
    ny = ny + extent

    ; Find the local maxima in the filtered image
    loc = llmx3d(a, sep, (extent / 2))
    if loc[0] eq -1 then begin
        message, 'No features found!', /inf
        return, -1
    endif

    ; Set up some stuff....
    nmax = n_elements(loc[*, 0])
    x = loc[*, 0]
    y = loc[*, 1]
    z = loc[*, 2]
    xl = x - fix(extent[0] / 2)
    xh = xl + extent[0] - 1
    yl = y - fix(extent[1] / 2)
    yh = yl + extent[1] - 1
    zl = z - fix(extent[2] / 2)
    zh = zl + extent[2] - 1
    m = fltarr(nmax)
    pd = fltarr(nmax)
    thresh = fltarr(nmax)
    nthresh = fltarr(nmax)

    ; Set up some masks
    rsq = lrsqd3d(extent, yratio = diameter[1] / diameter[0], $
        zratio = diameter[2] / diameter[0])
    mask = rsq lt ((diameter[0] / 2.)) ^ 2 + 1.
    shell = mask and rsq gt ((diameter[0] / 2. - 1.)) ^ 2
    nask = total(mask)
    ; rmask = (rsq*mask)+(1./6.)
    rmask = (rsq * mask)

    imask = make_array(extent[0], extent[1], extent[2], /float, /index) $
        mod (extent[0]) + 1.
    xmask = mask * imask
    imask = make_array(extent[1], extent[0], extent[2], /float, /index) $
        mod (extent[1]) + 1.
    ymask = mask * transpose(imask, [1, 0, 2])
    imask = make_array(extent[2], extent[1], extent[0], /float, /index) $
        mod (extent[2]) + 1.
    zmask = mask * transpose(imask, [2, 1, 0])

    ; Get the 'tops', i.e. peak heights
    tops = a[x, y, z]
    tops = tops[*]
    if keyword_set(threshold) then thresh = tops * threshold

    ; if 'threshold' then get the max shell values
    if keyword_set(threshold) then for i = 0l, nmax - 1l do nthresh[i] = $
        total(((a[xl[i] : xh[i], yl[i] : yh[i], zl[i] : zh[i]]) * mask) gt thresh[i]) / $
        total(((a[xl[i] : xh[i], yl[i] : yh[i], zl[i] : zh[i]]) * mask) gt 0)

    ; Estimate the mass
    for i = 0l, nmax - 1l do m[i] = total((a[xl[i] : xh[i], yl[i] : yh[i], $
        zl[i] : zh[i]] - thresh[i] > 0) * mask)

    ; do a masscut, and prevent divide by zeroes in the centroid calc.
    w = where(m gt masscut, nmax)
    if nmax eq 0 then begin
        message, 'No features found!', /inf
        return, -1
    endif
    xl = xl[w]
    xh = xh[w]
    yl = yl[w]
    yh = yh[w]
    zl = zl[w]
    zh = zh[w]
    x = x[w]
    y = y[w]
    z = z[w]
    m = m[w]
    tops = tops[w]
    thresh = thresh[w]
    nthresh = nthresh[w]

    message, strcompress(nmax) + ' features found.', /inf

    ; Setup some result arrays
    xc = fltarr(nmax)
    yc = fltarr(nmax)
    zc = fltarr(nmax)
    rg = fltarr(nmax)

    ; Calculate the radius of gyration^2
    for i = 0l, nmax - 1l do rg[i] = total((a[xl[i] : xh[i], yl[i] : yh[i], $
        zl[i] : zh[i]] - thresh[i] > 0) * rmask) / m[i]

    ; Calculate peak centroids
    for i = 0l, nmax - 1l do begin
        xc[i] = total((a[xl[i] : xh[i], yl[i] : yh[i], $
            zl[i] : zh[i]] - thresh[i] > 0) * xmask)
        yc[i] = total((a[xl[i] : xh[i], yl[i] : yh[i], $
            zl[i] : zh[i]] - thresh[i] > 0) * ymask)
        zc[i] = total((a[xl[i] : xh[i], yl[i] : yh[i], $
            zl[i] : zh[i]] - thresh[i] > 0) * zmask)
    endfor

    ; Correct for the 'offset' of the centroid masks
    xc = xc / m - ((float(extent[0]) + 1.) / 2.)
    yc = yc / m - ((float(extent[1]) + 1.) / 2.)
    zc = zc / m - ((float(extent[2]) + 1.) / 2.)

    ; Update the positions and correct for the width of the 'border'
    x = x + xc - extent[0] / 2
    y = y + yc - extent[1] / 2
    z = z + zc - extent[2] / 2

    if keyword_set(threshold) then $
        return, [transpose(x), transpose(y), transpose(z), $
        transpose(m), transpose(rg), transpose(tops), transpose(nthresh)] else $
        return, [transpose(x), transpose(y), transpose(z), $
        transpose(m), transpose(rg), transpose(tops)]
end

;+
; :Returns: any
;
; :Arguments:
;   image: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;   sep: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;   pad: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;
;-
function llmx3d, image, sep, pad
    compile_opt idl2

    a = image
    allmin = min(a)

    a[0, 0] = allmin ; tuck the min value into a before bytscl
    a = fix(bytscl(a)) ; convert image into bytscl'd integer array.
    allmin = a[0, 0] ; get it back-- cheese!

    nx = long(n_elements(a[*, 0, 0]))
    ny = long(n_elements(a[0, *, 0]))
    nz = long(n_elements(a[0, 0, *]))
    bignum = nx * ny * nz

    ; the diameter of the local max algorithm is 2*sep.
    ; extent is the next biggest odd integer.
    extent = fix(sep * 2.) + 1 ; i.e. mask is diameter 2*sep
    extent = extent + (extent + 1) mod 2
    rsq = lrsqd3d(extent, yratio = sep[1] / sep[0], zratio = sep[2] / sep[0])
    mask = rsq lt (sep[0]) ^ 2

    ; cast the mask into a one dimensional form-- imask!
    bmask = bytarr(nx, ny, extent[2])
    bmask[0 : extent[0] - 1, 0 : extent[1] - 1, *] = mask
    return, where(bmask gt 0)
    imask = where(bmask gt 0) + bignum - (nx * ny * (extent[2] / 2)) $
        - (nx * (extent[1] / 2)) - (extent[0] / 2)

    ; let's try Eric's hash table concept.
    ; set percentile to 0. if you want ever voxel to be a potential maximum
    ; set it to 0.8 or so if you have lots of tiny spikes, to run faster
    percentile = 0.7

    hash = bytarr(nx, ny, nz) + 1b
    ww = where(a[*, *, pad[2] : nz - pad[2] - 1] gt allmin, nww) + (nx * ny * pad[2])
    ss = sort(a[ww])
    s = ww[ss[percentile * nww : *]]
    ww = 0
    s = [reverse(s), 0] ; so it knows how to stop!
    ns = n_elements(s)

    idx = 0l
    rr = s[idx]
    m = a[rr]
    r = -1l
    i = -1
    erwidx = n_elements(s) - 1l
    repeat begin
        ; get the actual local max in a small mask
        actmax = max(a[(rr + imask) mod bignum])

        ; if our friend is a local max, then nuke out the big mask, update r
        if m ge actmax then begin
            r = [[r], [rr]]
            hash[(rr + imask) mod bignum] = 0
        endif else begin
            w = where(a[(rr + imask) mod bignum] lt m, nw)
            if nw gt 0 then hash[(rr + imask[w] mod bignum)] = 0
        endelse

        ; get the next non-nuked id
        ; 2nd half of this added 8-31-01 / ERW:
        repeat idx = idx + 1 until (hash[s[idx]] eq 1 or idx ge erwidx)
        ; if statement, and else action added 8-31-01 / ERW
        if (idx lt erwidx) then begin
            rr = s[idx]
            m = a[s[idx]]
        endif else begin
            m = allmin
        endelse
    endrep until m le allmin

    if n_elements(r) gt 1 then r = r[1 : *] else return, [-1l]

    x = (r mod (nx * ny) mod nx)
    y = (r mod (nx * ny) / nx)
    z = (r / (nx * ny))

    w = where((x gt pad[0]) and (x lt nx - pad[0] - 1) and $
        (y gt pad[1]) and (y lt ny - pad[1] - 1) and $
        (z gt pad[2]) and (z lt nz - pad[2] - 1), nw)
    if nw gt 0 then return, [[x[w]], [y[w]], [z[w]]] else return, [-1l]
end

;+
; :Returns: any
;
; :Arguments:
;   extent: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;
; :Keywords:
;   yratio: bidirectional, optional, any
;     Placeholder docs for argument, keyword, or property
;   zratio: bidirectional, optional, any
;     Placeholder docs for argument, keyword, or property
;
;-
function lrsqd3d, extent, yratio = yratio, zratio = zratio
    compile_opt idl2

    if not keyword_set(yratio) then yratio = 1.
    if not keyword_set(zratio) then zratio = 1.
    if n_elements(extent) eq 1 then ext = intarr(3) + extent else ext = extent
    x = ext[0]
    y = ext[1]
    z = ext[2]

    r2 = fltarr(x, y, z, /nozero)
    xc = float(x - 1) / 2.
    yc = float(y - 1) / 2.
    zc = float(z - 1) / 2.

    yi = fltarr(x) + 1
    xi = fltarr(y) + 1

    xa = (findgen(x) - xc)
    xa = xa ^ 2
    ya = (findgen(y) - yc) / yratio
    ya = ya ^ 2
    za = (findgen(z) - zc) / zratio
    za = za ^ 2

    for k = 0, z - 1 do begin
        r2[*, *, k] = (xi ## xa) + (ya ## yi) + za[k]
    endfor

    return, r2
end