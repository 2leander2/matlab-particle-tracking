;+
; NAME:
;     msd_kevin.pro 16/09/10 Kevin Mutch
;                   08/10/10 Changed the procedure which keeps t=0 particles, now rely on subset function (KJM), previously used where (t=0) and 
;                   kept ID's below no of particles at t=0.
;                   19/12/12 Changed the code to properly calculate for 3d datasets
;                   
; PURPOSE:
;     This function calculates the time-dependent mean squared displacement, i.e. always from t=0, so no time averaging is included.
;     It does exactly the same as msd_marco but is coded differently and also incorporates the ability to move to 3D.
;
; CATEGORY:
;     Data Processing
;
; CALLING SEQUENCE:
;     msd=msd_kevin(tarray,tw=tw,dim=dim,logstep=logstep,timestep=timestep,micperpix=micperpix,outfile=outfile)
;
; INPUTS:
;     tarray:     EITHER a filename/wildcard that matches gdf files from 'track.pro' OR the track output array itself.
;                 The average is calculated for all valid pairs of positions-- i.e. it is overcounted.
;                 NB: if 'tracks' is a wildcard matching several files, the routine will combine the results into one MSD.
;
; KEYWORDS:
;     tw:         waiting time, this should be 0 in most cases
;     dim:        is the spatial dimensionality of the data, defaults to 2.
;     logstep:    an optional keyword (set logstep=1 when desired), which allows MSD calculations for much fewer points - is much quicker.
;     timestep:   is the number of seconds between frames (e.g. 1/60.)
;     micperpix:  is set to the pixel size to convert the input data file to microns if that has not been done already.
;                 If it is a single number, the magnification is assumed to be isotropic, otherwise, provide a dim-dimensional vector.
;     outfile:    will save the result to a gdf file named 'outfile', which is useful for batch file operation.
;
; OUTPUTS:
;     MSD array - 2D [t, <x>, <y>, <x^2>, <y^2>, <x^2>+<y^2>, N]
;                 3D [t, <x>, <y>, <z>, <x^2>, <y^2>, <z^2>, <x^2>+<y^2+<z^2>, N]
;     In actual fact, the values of <x^2> and <y^2> (and <z^2>) are corrected for possible drift by subtracting the squares of <x> and <y> (and <z>)
;     So actual output array: [t, <x>, <y>, <x^2>-<x>^2, <y^2>-<y>^2, <x^2>+<y^2>, N]
;
;
; NOTES:
;     The variances are presumably what you are interested in.  The means are there merely to give you an idea of the average 'drift'
;     in the data (and because <x>^2 has to be subtracted from the variances).  'N' can be used for error estimation: the error
;     in the variance < x(dt)^2 > ~ < x(dt)^2 >/sqrt( N(dt) ).
;-
function msd_kevin,tarray,tw=tw,dim=dim,logstep=logstep,timestep=timestep,micperpix=micperpix,outfile=outfile

  if not keyword_set(timestep) then timestep=1.0D
  if not keyword_set(micperpix) then micperpix=[0.105,0.1059]
  if not keyword_set(dim) then dim=2
  if not keyword_set(tw) then tw=0
  
  ncol=n_elements(tarray(*,0))
  
  tarr=subset(tarray,tw)
  maxt=max(tarr(ncol-2,*))
  
  for i=0,dim-1 do tarr(i,*)=tarr(i,*)*micperpix(i) ;converts coordinates into pixels
  all=[tarr(0:dim-1,*),tarr(ncol-2:ncol-1,*)] ;trims array to remove brightness, eccentricity and radius of gyration
  ncol=dim+2.
  
  if not keyword_set(logstep) then BEGIN
    dt=findgen(maxt+1)
    dt=dt(1:maxt)
    outmsd=dblarr(2*dim+3,maxt)
    ndt=maxt
  endif else BEGIN
    dt=round(1.15^findgen(100))
    dt=dt(uniq(dt))
    w=where(dt le maxt,ndt)
    dt=dt(w)
    outmsd=dblarr(2*dim+3,ndt)
  endelse
  
  for i=0,ndt-1 do begin
    j=dt(i)
    
    if (i mod 10) eq 0 then message,'calculating dt: ' +strcompress(string(j)) +' from' +strcompress(string(maxt)),/inf
    
    w=where((all(ncol-2,*) eq 0) or (all(ncol-2,*) eq j))
    keepers=all(*,w)
    keepers=keepers(*,sort(keepers(ncol-1,*)))
    diff=keepers-shift(keepers,0,1)
    w=where((diff(ncol-2,*) eq j) and (diff(ncol-1,*) eq 0))
    if (w(0) eq -1) then BEGIN
      deltaxy=fltarr(dim)
    endif else BEGIN
      deltaxy=diff(*,w)
    endelse
    deltaxy=deltaxy(0:dim-1,*)
    if (n_elements(deltaxy(0,*)) le 1) then begin
      deltaxy=reform(deltaxy,dim,1)
    endif else begin
      deltaxy=deltaxy
    endelse
    totalxy=total(deltaxy,2)
    deltaxysq=deltaxy^2
    if (n_elements(deltaxysq(0,*)) le 1) then begin
      deltaxysq=reform(deltaxysq,dim,1)
    endif else begin
      deltaxysq=deltaxysq
    endelse
    totalxysq=total(deltaxysq,2)
    deltar=total(deltaxysq,1)
    N=n_elements(deltar)
    
    outmsd(0,i)=j
    outmsd(1:dim,i)=totalxy/N
    outmsd(dim+1:2*dim,i)=totalxysq/N
    outmsd(2*dim+1,i)=(total(deltar))/N
    outmsd(2*dim+2,i)=N
    
  endfor
  
  outmsd(0,*)=outmsd(0,*)*timestep ;corrects for actual time
  for i=1,dim do outmsd(dim+i,*)=outmsd(dim+1,*)-outmsd(i,*)^2 ;this removes drift in x - <x> should be 0 but may not be, so find <x^2>-<x>^2
  outmsd(2*dim+1,*)=total(outmsd(dim+1:2*dim,*),1) ;now find (<x^2>+<y^2>)-(<x>^2+<y>^2)
  
  plot,outmsd(0,*),outmsd(dim+2,*),psym=6,/xl,/yl,xtitle='Time / sec', ytitle='MSD in y',title='MSD'
  
  if keyword_set(outfile) then BEGIN
    write_gdf,outmsd,outfile
  endif
  
  return, outmsd
end