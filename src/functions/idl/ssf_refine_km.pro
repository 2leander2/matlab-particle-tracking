;+
; NAME:
;     ssf_refine_km.pro based largely upon ssf_refine from Matthew Jenkins, updated 16/11/12, finalised 07/12/12 Kevin Mutch
;     Modifications: 1. Deals with edge particles differently meaning their coordinates are more reliable than from the original ssf_refine
;                    2. The minimum in the chi-squared surface is scrutinised to be more certain that it truly is the minimum. In cases where 
;                       it may not be, the centre is taken as being the middle of the surface (an approximation) or can be determined by setting 
;                       the keyword "fix"
;                    3. The interpolated coordinates are fitted to a quadratic function and the minimum of this function taken. This gives coordinates with
;                       higher precision that the typical interpolation. In cases where it is not possible to fit a quadratic, the minimum is taken as 
;                       previously.
;                    4. An estimate of the error on each particle is made, also from the quadratic fit, as the point where the value of chi-squared 
;                       reaches twice the minimum value.
;                    5. An alernative option is included to allow the removal of duplicate particles. By setting a value of duplicates to 2R i.e. 
;                       the position of first peak in g(r), the sub-routine duplicates.pro searches the data for particles which are closer than 
;                       0.6*2R. In cases of noisy data or images where some large particles appear, these can sometimes be wrongly determined by 
;                       feature3d as two or even more features. The refinement typically results in coordinates of these features which are very 
;                       similar/the same so setting duplicates allows the removal of multiple features which are actually the same particle 
;                       (a check is to see if there are spikes at low values in g(r)).
;
; CATEGORY:
;     Image Processing
;
; PROCEDURE:
;     This code takes in a list of sensible but not perfect 3d co-ordinates, such as those produced by feature3d, and extracts from these an
;     estimate of the true image of a sphere (see note below).  By comparing the local environment of a supposed particle location with the
;     expected image of a sphere, the code determines whether each is really a good fit, and whether small lateral and axial displacements
;     would result in a better fit.  The best fit for a displacement in each direction taken as the improved particle location.
;     The actual value of the displacements used depends on the sample; in our data, 2 pixels in each direction is often sufficient
;     (controlled with the variable "iterate", below), but we have also used [3,3,3], [4,4,4], and [5,5,5].  This number should be
;     larger than the maximum possible error in the centroid co-ordinate, but as small as possible to reduce computational time.
;
; CALLING SEQUENCE:
;     features = ssf_refine_km(image, features, extent, sigma=sigma, precision=precision, filter=filter, r_allowed=r_allowed)
;
; INPUTS:
;     a:          the three-dimensional image from which the co-ordinates are to be found.
;     f:          the output from the famous feature3d, that is, the co-ordinates returned by the centroiding procedure. (For details,
;                 consult Eric Weeks' webpage; feature3d is the 3d version of the widely-used Crocker/Grier/Weeks code; see also below for reference.)
;     extent:     the (3d) size of the feature, must be odd valued; (usually) same as that used in feature3d.  e.g. [15., 15., 13.]
;
; KEYWORDS:
;     sigma:      set to make chi-square values really chi-square rather than sum of squared differences.  NOT REQUIRED!; if not specified, = 1.
;     precision:  number of sub-pixel points to evaluate at.  100 is certainly overkill, but code runs tolerably quickly at this.  Default = 10.
;     filter:     set this to apply optional median filter for each slice in turn.  Optional.
;     r_allowed:  this allows you to specify proportion of extracted ssf to retain.  Optional; by default the whole ssf is used.
;     duplicates: set to the diameter of the particles to remove features which are duplicates
;     fix:        set to attempt to locate the centre of the chi-squared surface for those particles where it is not clear, rather than assuming a value
;     cal:        voxel size and radius i.e. [x,y,z,r], should be specified if duplicates is to be used
;       
; OUTPUTS:
;     fchi[3,*]:    contains the individual particle sum-of-square-differences (i.e. how much it differed from the "true" ssf)
;     fchi[4:6,*]:  contains an error estimate (in pixels) of the co-ordinates
;     fchi[7:*,*]:  contains any extra information from the original array i.e. brightness, size etc.
;     fchi[11,*]:   only when fix is used, contains the value of 1 for the particles which were troublesome, 0 otherwise.
;
; REQUIRES:
;     extract_ssf.pro   Extracts estimate of ssf from an image
;     polint.pro        Performs polynomial interpolation following Numerical Recipes (I did not write this!)
;     monotonic.pro
;-
function ssf_refine_km,a,f,extent,ssf=ssf,sigma=sigma,precision=precision,filter=filter,r_allowed=r_allowed,duplicates=duplicates,fix=fix,address=address,cal=cal

  if not keyword_set(precision) then precision = 100.
  if not keyword_set(sigma) then sigma=1. ;sigma=1 means that all reported chi-square values are simply mean square differences i.e. no weighting
  alpha=1.0 ;alpha concerns variable sigma depending on peak height of individual feature (see "scale" array later).
  if not keyword_set(cal) then cal=[0.105,0.1059,0.2,0.78] else cal=cal
  
  if keyword_set(address) then begin
    ok=query_tiff(a,info)
    boxsize=intarr(3)
    boxsize(0:1)=info.dimensions
    boxsize(2)=info.num_images
  endif else begin
    boxsize=[n_elements(a(*,0,0)),n_elements(a(0,*,0)),n_elements(a(0,0,*))]
  endelse
  
  cl=ceil(extent/2)
  ;fcl=eclip(f,[0,cl(0)-1,boxsize(0)-cl(0)],[1,cl(1)-1,boxsize(1)-cl(1)],[2,cl(2)-1,boxsize(2)-cl(2)])
  fcl=eclip(f,[0,cl(0),boxsize(0)-cl(0)-1],[1,cl(1),boxsize(1)-cl(1)-1],[2,cl(2),boxsize(2)-cl(2)-1])
  print,'Clipped features to:',[0,cl(0),boxsize(0)-cl(0)-1],[1,cl(1),boxsize(1)-cl(1)-1],[2,cl(2),boxsize(2)-cl(2)-1]
  nparts=n_elements(fcl(0,*))
  id=findgen(1,nparts)
  junk=fcl(3:*,*)
  fint=[fcl(0:2,*),id]
  fint(0:2,*)=round(fint(0:2,*))
  
  coorderr=fltarr(6,nparts)
  
  ;Optionally apply median filter to each slice in turn
  if keyword_set(filter) then begin
    for ii=0,(size(a))[3]-1 do begin
      a[*,*,ii]=median(a[*,*,ii],3,/even)
    endfor
  endif
  
  if keyword_set(ssf) then begin
    ssf=ssf
  endif else begin
    print,'% ssf_refine: Generating ssf'
    ssf = extract_ssf_km(a,fcl,extent) ;extract_ssf.pro: looks through the original image and finds an estimate to the true image of a sphere.
  endelse
  ssfraw=ssf
  
  ;rchop specifies region that should be chopped from ssf
  rchop=floor(extent/2.) & ex=rchop
  if not keyword_set(r_allowed) then r_allowed=1.
  
  ;now chop out centre of ssf only
  for ii=0,(size(ssf))[1]-1 do begin
    for jj=0,(size(ssf))[2]-1 do begin
      for kk=0,(size(ssf))[3]-1 do begin
        ;eqn of ellipse is (x-xo)^2/a^2 + (y-yo)^2/b^2 + (z-zo)^2/c^2 = 1, where a,b,c are semi-major axes (radii!) in x,y,z resp.
        if (float(ii)-rchop[0])^2/(rchop[0])^2 + (float(jj)-rchop[1])^2/(rchop[1])^2 + (float(kk)-rchop[2])^2/(rchop[2])^2 ge r_allowed THEN ssf[ii,jj,kk]=0
        
      endfor;kk
    endfor;jj
  endfor;ii
  
  if max(ssf) gt 255 then begin
    ssf(*,*,*)=((ssf(*,*,*)-min(ssf))/(max(ssf)-min(ssf)))*(1024.0-1D-4)
  endif else begin
    ssf=bytscl(ssf)
  endelse
  
  print,'% ssf_refine: Generated ssf'
  
  wh=where(ssf gt 0,complement=nwh)
  n=n_elements(wh)
  
  iterate=[2,2,2]  ;size of "iteration zone" to search.
  ncol=2.*iterate(0)+1
  num_iter=ncol*ncol*ncol
  
  sumsq=fltarr(ncol,ncol,ncol,nparts)
  chiB2=sumsq & chiB2[*]=0. & nb=chiB2 ;chib2 is chi-squared but only for those pixels that lie "acceptably close" to expected value
  whmin=intarr(2,nparts)
  whsumsqmin=whmin
  ;wh2sumsqmin=whsumsqmin
  scale=fltarr(nparts)
  feature=fltarr(extent) ;just in case first
  fmod=[[findgen(ncol)-iterate[0]], [findgen(ncol)-iterate[1]], [findgen(ncol)-iterate[2]]]
  
  fnew=fltarr(3,nparts) & fchi=fnew & bestchi=fnew(0,*)
  temp=fnew & chitemp=fix(temp)
  feat=fltarr(2.*ex[0]+1.,2.*ex[1]+1.,2.*ex[2]+1.)
  
  for i=0L, nparts-1 do begin
    if i mod 100 eq 0 then print,'% ssf_refine: Testing chi-squared on grid',i,' of ',nparts-1
    
    for j=0, ncol-1 do begin
      for k=0, ncol-1 do begin
        for l=0, ncol-1 do begin
        
          if fint[0,i]+fmod[j,0]-ex[0] ge 0 and fint[0,i]+fmod[j,0]+ex[0] lt boxsize[0] and $
            fint[1,i]+fmod[k,1]-ex[1] ge 0 and fint[1,i]+fmod[k,1]+ex[1] lt boxsize[1] and $
            fint[2,i]+fmod[l,2]-ex[2] ge 0 and fint[2,i]+fmod[l,2]+ex[2] lt boxsize[2] then begin
            
            if not keyword_set(address) then begin
              feat=a[fint[0,i]+fmod[j,0]-ex[0]:fint[0,i]+fmod[j,0]+ex[0],fint[1,i]+fmod[k,1]-ex[1]:fint[1,i]+fmod[k,1]+ex[1],fint[2,i]+fmod[l,2]-ex[2]:fint[2,i]+fmod[l,2]+ex[2]]
            endif else begin
              feat=fltarr(2.*ex[0]+1.,2.*ex[1]+1.,2.*ex[2]+1.)
              startz=fint[2,i]+fmod[l,2]-ex[2]
              rect=[fint[0,i]+fmod[j,0]-ex[0],fint[1,i]+fmod[k,1]-ex[1],2.*ex(0)+1,2.*ex(1)+1]
              for m=0,2.*ex[2] do begin
                feat(*,*,m)=read_tiff(a,image_index=startz+m,sub_rect=rect)
              endfor
            endelse
            
            scale[i]= float(max(ssf[wh])) / float(max(feat[wh]))   ;scale each particle by ratio of its peak height to that of ssf, and store
            feat = feat * scale[i]
            sumsq[j,k,l,i]=total((float(ssf[wh])-float((feat[wh])))^2)/n/(sigma^2)
            
          endif else begin
            feat[*]=-100 ;to ensure huge chi-squared when out of bounds
            sumsq[j,k,l,i]=100000
          ;            scale[i]= float(max(ssf[wh])) / float(max(feature[wh]))
          ;            feature = feature * scale[i]
          ;            sumsq[j,k,l,i]=total((float(ssf[wh])-float((feature[wh])))^2)/n/(sigma^2)
          endelse
          
          ;now find chiB, the sum of square differences considering only those pixels which could realistically originate within single particle under consideration
          wh3=where(abs(float(ssf)-float(feat)) le alpha*sigma*scale[i] AND ssf gt 0) ;now try again, but with cutoff dependent on SNR FOR THAT PARTICLE
          if wh3[0] ne -1 then begin
            nb[j,k,l,i]=n_elements(wh3)
            chiB2[j,k,l,i]=total((float(ssf[wh3])-float(feat[wh3]))^2)/nb[j,k,l,i]
          endif ;else begin
        endfor ;l
      endfor ;k
    endfor;j
    
    whmin[i]=(where(chiB2[*,*,*,i] eq min(chiB2[*,*,*,i])))[0]
    whsumsqmin[0,i]=(where(sumsq[*,*,*,i] eq min(sumsq[*,*,*,i])))[0]
    wheretomulti,sumsq(*,*,*,i),whsumsqmin(0,i),xm,ym,zm
    ;
    xslice=reform(sumsq(*,ym,zm,i),ncol)
    yslice=reform(sumsq(xm,*,zm,i),ncol)
    zslice=reform(sumsq(xm,ym,*,i),ncol)
    ;
    dx=monotonic(deriv(xslice),condition=0.1)
    dy=monotonic(deriv(yslice),condition=0.1)
    dz=monotonic(deriv(zslice),condition=0.1)
    ;
    if dx eq 0 or dy eq 0 or dz eq 0 then begin
      whsumsqmin(0,i)=62
      whsumsqmin(1,i)=1
    endif
    
    wheretomulti,sumsq(*,*,*,i),whsumsqmin(0,i),x,y,z
    chitemp(0,i)=x & chitemp(1,i)=y & chitemp(2,i)=z
    
  endfor ;i
  
  if keyword_set(fix) then begin
    w=where(whsumsqmin(1,*) eq 0,complement=nw,newparts)
    check=fint(*,nw)
    fint(*,nw)=0
    for i=0,2 do begin
      fchi(i,w)=fint(i,w)-iterate(i)+chitemp(i,w)
      fchi(i,nw)=0
    endfor
  endif else begin
    newparts=nparts
    for i=0,2 do begin
      fchi(i,*)=fint(i,*)-iterate(i)+chitemp(i,*)
    endfor
  endelse
  
  curve=fltarr(3,ncol,nparts)
  
  for i=0,nparts-1 do begin
    bestchi(i)=sumsq(chitemp(0,i),chitemp(1,i),chitemp(2,i),i)
    curve(0,*,i)=reform(sumsq[*,chitemp(1,i),chitemp(2,i),i],ncol)
    curve(1,*,i)=reform(sumsq[chitemp(0,i),*,chitemp(2,i),i],ncol)
    curve(2,*,i)=reform(sumsq[chitemp(0,i),chitemp(1,i),*,i],ncol)
  endfor
  
  ;~~~~Added 15/11/12 to take care (to some extent) of edge particles.
  
  flags=fltarr(4,nparts)
  
  wx=where(curve(0,*,*) eq 100000,nwx)
  wy=where(curve(1,*,*) eq 100000,nwy)
  wz=where(curve(2,*,*) eq 100000,nwz)
  nw=[nwx,nwy,nwz]
  
  for i=0,2 do begin
  
    if nw(i) gt 0 then begin
      if i eq 0 then w=wx else if i eq 1 then w=wy else if i eq 2 then w=wz
      ww=fltarr(2,nw(i))
      ww(0,*)=fix(w(*) mod ncol) & ww(1,*)=fix((w(*)/ncol))
      u=uniq(ww(1,*))
      uu=u-shift(u,1)
      if u(0) eq 1 then uu(0)=2 else uu(0)=1
      flags(i,ww(1,u(*)))=uu(*)
    endif
    
  endfor
  
  for i=0,nparts-1 do flags(3,i)=total(flags(0:2,i))
  edge=where(flags(3,*) ne 0,nedge,complement=bulk)
  
  fintedge=fint(*,edge)
  fintbulk=fint(*,bulk)
  
  ;~~~~~~~~~~~~~~~~~~~
  
  fnew=fix(fnew)
  fchi=fix(fchi)
  
  print,'% ssf_refine: Finished finding minimum of hypersurface to nearest pixel'
  
  ;** BEGIN : INTERPOLATION FROM sumsq/chib2
  wh_min=fltarr(3,nparts)
  interpolation_error=fltarr(3,nparts)
  subpix=fltarr(3,precision+1)
  err=subpix
  
  fchi=float(fchi)
  chisq=fltarr(nparts)
  ;Deal with particles located at the edges
  for feat=0L,nedge-1 do begin
  
    if feat eq 0 then print,'Dealing first with particles at the edges'
    
    if fchi(0,fintedge(3,feat)) ne 0 then begin
    
      for k=0,2 do begin ;dimensions
        if flags(k,fintedge(3,feat)) le 1 then begin
          if flags(k,fintedge(3,feat)) eq 0 then begin
          
            ina=findgen(n_elements(curve(k,*,fintedge(3,feat))))
            arr=curve(k,*,fintedge(3,feat))
            
            for i=0L,precision do begin
              adjust=float(i)/float(precision) - .5
              eval=chitemp(k,fintedge(3,feat))+adjust
              ;POLINT, findgen(n_elements(curve(k,*,fintedge(3,feat)))), curve(k,*,fintedge(3,feat)), eval, res, error
              POLINT, ina, arr, eval, res, error
              subpix(k,i)=res
              err(k,i)=error
            endfor
          endif else begin
          
            wti=where(curve(k,*,fintedge(3,feat)) ne 100000,nti)
            ina=findgen(nti)+wti(0)
            arr=curve(k,wti(*),fintedge(3,feat))
            
            for i=0L,precision do begin
              adjust=float(i)/float(precision) - .5
              eval=chitemp(k,fintedge(3,feat))+adjust
              
              POLINT, ina, arr, eval, res, error ;polint.pro is a code I downloaded from the web, adapted from Numerical Recipes by W. Landsman.
              subpix(k,i)=res
              err(k,i)=error
            endfor
          endelse
        endif
      endfor
      
      for k=0,2 do begin
        xcoo=findgen(precision+1)
        p=poly_fit(xcoo,subpix(k,*),2,chisq=fro)
        chisq(fintedge(3,feat))=fro
        newmin=(-1*p(1))/(2*p(2))
        diff=newmin/precision-0.5
        wmin=where(subpix(k,*) eq min(subpix(k,*)),nwim)
        if nwim gt 0 then wm=mean(wmin) else wm=wmin(0)
        if (p(2) lt 0 or abs(diff) gt 1.5 or chisq(fintedge(3,feat)) gt 0) then wh_min(k,fintedge(3,feat))=wm else wh_min(k,fintedge(3,feat))=newmin
        
        p(0)=p(0)+2*((p(1)^2-4*p(0)*p(2))/(4*p(2)))
        x1=(-p(1)-sqrt(p(1)^2-4*p(0)*p(2)))/(2*p(2))
        x2=(-p(1)+sqrt(p(1)^2-4*p(0)*p(2)))/(2*p(2))
        coorderr(2*k,fintedge(3,feat))=(abs(x1)+abs(x2))/(2.*precision)
        coorderr(2*k+1,fintedge(3,feat))=fro
        
      endfor
    endif
  endfor
  
  for feat=0L, newparts-nedge-1 do begin ;for each feature
  
    if feat mod 100 eq 0 then print,'% ssf_refine: Finding minimum of hypersurface by interpolation ',feat,' of ',newparts-nedge-1
    
    if fchi(0,fintbulk(3,feat)) ne 0 then begin
    
      for k=0,2 do begin
      
        ina=findgen(n_elements(curve(k,*,fintbulk(3,feat))))
        arr=curve(k,*,fintbulk(3,feat))
        
        for i=0L,precision do begin
        
          adjust=float(i)/float(precision) - .5
          eval=fltarr(3)
          eval(k)=chitemp(k,fintbulk(3,feat))+adjust
          ;  POLINT, findgen(n_elements(curve(k,*,fintbulk(3,feat)))), curve(k,*,fintbulk(3,feat)), eval(k), res, error
          POLINT, ina, arr, eval(k), res, error
          subpix(k,i)=res
          err(k,i)=error
        endfor
        
      endfor ;i
      
      for k=0,2 do begin
        xcoo=findgen(precision+1)
        p=poly_fit(xcoo,subpix(k,*),2,chisq=fro)
        chisq(fintbulk(3,feat))=fro
        newmin=(-1*p(1))/(2*p(2))
        diff=newmin/precision-0.5
        wmin=where(subpix(k,*) eq min(subpix(k,*)),nwim)
        if nwim gt 0 then wm=mean(wmin) else wm=wmin(0)
        if (p(2) lt 0 or abs(diff) gt 1.5 or chisq(fintbulk(3,feat)) gt 0) then wh_min(k,fintbulk(3,feat))=wm else wh_min(k,fintbulk(3,feat))=newmin
        
        p(0)=p(0)+2*((p(1)^2-4*p(0)*p(2))/(4*p(2)))
        x1=(-p(1)-sqrt(p(1)^2-4*p(0)*p(2)))/(2*p(2))
        x2=(-p(1)+sqrt(p(1)^2-4*p(0)*p(2)))/(2*p(2))
        coorderr(2*k,fintbulk(3,feat))=(abs(x1)+abs(x2))/(2.*precision)
        coorderr(2*k+1,fintbulk(3,feat))=fro
        
      endfor
    endif
  endfor ;feat
  
  for part=0L,nparts-1 do begin ;pick out new, improved coords
    w=where(fchi(0,*) eq 0)
    for k=0,2 do fchi(k,part)=fchi(k,part)+wh_min(k,part)/precision-0.5
    fchi(0:2,w)=0
  endfor ;part
  
  for k=0,2 do begin
    if flags(k,feat) gt 1 then fchi(k,fintedge(3,feat))=fcl(k,fintedge(3,feat))
  endfor
  
  if keyword_set(fix) then begin
    ssf_refine_big,a,check,ssfraw,extent,r_allowed=r_allowed
    fchi = [fchi,reform(bestchi,1,n_elements(fcl[0,*])),coorderr(0,*),coorderr(2,*),coorderr(4,*),junk]
    fchi=[fchi,reform(fltarr(n_elements(fchi(0,*))),1,n_elements(fchi(0,*)))]
    for i=0,n_elements(check(0,*))-1 do begin
      fchi(0:2,check(3,i))=check(0:2,i)
      fchi(3,check(3,i))=check(4,i)
      fchi(4:6,check(3,i))=check(5:7,i)
      fchi(11,check(3,i))=1
    endfor
    w=where(fchi(0,*) ne 0)
    fchi=fchi(*,w)
  endif else begin
    fchi = [fchi,reform(bestchi,1,n_elements(fcl[0,*])),coorderr(0,*),coorderr(2,*),coorderr(4,*),junk] ;add column with chi to output coordinates.
  endelse
  
  if keyword_set(duplicates) then begin
    duplicates,fchi,cal[0:2],cal[3],8
  endif
  
  fchi=eclip(fchi,[0,cl(0),boxsize(0)-cl(0)-1],[1,cl(1),boxsize(1)-cl(1)-1],[2,cl(2),boxsize(2)-cl(2)-1])
  return, fchi
  
end