function monotonic,array,condition=condition
  compile_opt idl2
  
  ;; Change from decreasing to increasing
  increasing = array[n_elements(array) - 1] GT array[0]
  IF NOT increasing THEN $
    array = -array
    
  ;; Difference between consecutive elements of array
  array_difference = array[1:*] - array[0:n_elements(array) - 1]
  
  ;; Any neighbouring elements equal or decreasing?
  if keyword_set(condition) then begin
  
    m=max(array_difference)*condition
    res=where(array_difference le 0 and abs(array_difference) ge m,n_decreasing)
    is_monotonic = n_decreasing EQ 0
    
  endif else begin
  
    res = where(array_difference LE 0, n_decreasing)
    is_monotonic = n_decreasing EQ 0
    
  endelse
  return, is_monotonic
END