function call_wheretomulti, array, indices
  compile_opt idl2
  WhereToMulti, array, indices, col, row, frame
  
  n = n_elements(col)
  if n_elements(frame) gt 0 then begin
     res = make_array(3, n, type=size(col, /type))
     res[0, *] = col
     res[1, *] = row
     res[2, *] = frame
     return, res
  endif else begin
     res = make_array(2, n, type=size(col, /type))
     res[0, *] = col
     res[1, *] = row
     return, res
  endelse
end
