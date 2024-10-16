;read_tiff_km.pro
;18 April 2005
;Matthew Jenkins
;This function reads in a VTEye-style tiff file.  This routine can handle more than 8-bit images!

function read_vteye_tiff,fn

  ok = query_tiff(fn, info)
  start = 0
  stop = info.num_images-1
  
  print, info.dimensions
  
  bytes=info.bits_per_sample
  if bytes eq 8 then image=bytarr(info.dimensions[0],info.dimensions[1],info.num_images) else image=fltarr(info.dimensions[0],info.dimensions[1],info.num_images)
  
  FOR i=start, stop DO BEGIN
    image[*,*,i]=read_tiff(fn, image_index=i)
  ENDFOR
  
  print,'%read_vteye_tiff_Patrick: Succesfully read in file ',fn
  
  return,image
end
