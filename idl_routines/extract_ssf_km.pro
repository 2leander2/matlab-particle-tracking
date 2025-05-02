;+
; NAME:
;     extract_SSF_km.pro
;
; PURPOSE:
;     This function extracts from the output from feature3d and the original image used to obtain this output the SSF of a particle
;     (i.e. it forms a mean particle image).  It was originally written to produce an expected sphere image for use in the SSF Refinement 
;     procedure, described in detail in:
; 
; CALLING SEQUENCE:
;     SSF = extract_SSF(image, features, extent, filtered=filtered)
;
; INPUTS:
;     image:     the original image in which the features were found
;     features:  the full path and filename of the feature output file to use.  Must be a .gdf file in this implementation.
;     extent:    a three-vector specifying the feature size.  It would be unusual to specify other than that used in particle location.
;     filtered:  if set, function calculates filtered image and returns SSF post-filtering with bpass3d. (Seldom used.)
;
; OUTPUTS:
;     SSF:       a 3d array containing an approximation to the true image of a sphere.
;-
function extract_ssf_km,a,f,extent,subset=subset

  if keyword_set(subset) then begin
    h=histogram(f(4,*),locations=l,nbins=50)
    g=gaussfit(l,h,fitz,nterms=3)
    w=where(f(4,*) ge (1-subset)*fitz(1) and f(4,*) le (1+subset)*fitz(1))
    fint=f(0:2,w)
  endif else begin
    fint=f(0:2,*)
  endelse
  
  m=max(a)
  if m gt 255. then max=1024. else max=255.
  
  ;fint=f[0:2,*]
  fint=round(fint)
  
  ;define array to take SSF (one version for each of unfiltered and filtered images)
  SSF=fltarr(extent)
  filtered_SSF=SSF
  SSF_intensity=SSF   ;SSF_intensity will be an intensity-averaged SSF rather than a number-averaged one--this means that brighter particle images
  ;are more important in finding mean SSF (I tried both and it didn't seem to make much difference.)
  
  for i=0L,n_elements(fint[0,*])-1 do begin ;FOR each feature DO
    cpi=a[(fint[0,i]-(floor(extent[0]/2.))):(fint[0,i]+(floor(extent[0]/2.))), (fint[1,i]-(floor(extent[1]/2.))):(fint[1,i]+(floor(extent[1]/2.))),(fint[2,i]-(floor(extent[2]/2.))):(fint[2,i]+(floor(extent[2]/2.)))]
    ;SSF=SSF+cpi*255./max(cpi)
    SSF=SSF+cpi*max/max(cpi)
    SSF_intensity=SSF_intensity+cpi
  endfor
  
  SSF=SSF/n_elements(fint[0,*])
  SSF_intensity=SSF_intensity/n_elements(fint[0,*])
  
  return, SSF
  
END