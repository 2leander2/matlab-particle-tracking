;+
; NAME:
;     subset.pro 30/09/10 Kevin Mutch, modified 18/12/12 to remove for loop and speed up calculation
; 
; PURPOSE:
;     This function reads in an array of 2D tracked data (arrayin) and a chosen waiting time (tw) and returns the full trajectories for all particles
;     which appear at tw, i.e. the array is stripped of all particles for which information at tw is not present, and the times are shifted to 0.
; 
; CALLING SEQUENCE:
;     strippedarray=subset(array,tw)
;
; INPUTS:
;     arrayin:   array of tracked data
;     tw:        a chosen waiting time (as frame number).
;     
; OUTPUTS:
;     out:       array stripped of all non-necessary data and all times changed bt tw i.e. t'=t-tw
;     
; REQUIRES:
;     match2.pro    
;-
function subset,arrayin,tw

  message,'Calculating reduced array for a waiting time of' +strcompress(string(tw)),/inf
  
  ncol=n_elements(arrayin(*,0))
  w=where(arrayin(ncol-2,*) ge tw,no)
  array=arrayin(*,w)
  
  wt=where(arrayin(ncol-2,*) eq tw)
  arrayindices=arrayin(*,wt)
  indices=arrayindices(ncol-1,*)
  indices=reform(indices,n_elements(indices))
  
  max=n_elements(indices)
  
  message,'Number of particle IDs being retained:' +strcompress(string(max)),/inf
  
  idcol=arrayin(ncol-1,*)
  idcol=reform(idcol,n_elements(idcol))
  
  match2,idcol,indices,suba,subb
  w=where(suba ge 0)
  out=array(*,w)
  out(ncol-2,*)=out(ncol-2,*)-tw
  
  return,out
  
end