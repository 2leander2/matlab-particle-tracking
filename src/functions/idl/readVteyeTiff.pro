;+
; :Description:
;   This function reads in a tiff file and returns the image data as a 3D array.
;   Right now, it only supports 8 and 16 bit images to be consistent. Adding support for other bit depths is trivial.
;
; :Returns: Array<byte/uint>
;
; :Arguments:
;   filePath: bidirectional, required, any
;     The path to the file to be read.
;
; :Return value:
;   The image data as a 3D array.
;
;-
function readVteyeTiff, filePath
    compile_opt idl2

    ok = query_tiff(filePath, info)
    if not ok then begin
        message, 'readVteyeTiff.pro: Could not read file ' + filePath
    endif

    bytes = info.bits_per_sample
    if bytes eq 8 then begin
        image = bytarr(info.dimensions[0], info.dimensions[1], info.num_images)
    endif else if bytes eq 16 then begin
        image = uintarr(info.dimensions[0], info.dimensions[1], info.num_images)
    endif else begin
        message, 'readVteyeTiff.pro: Unsupported number of bytes per pixel: ' + strtrim(bytes, 2)
    endelse

    for i = 0, info.num_images - 1 do begin
        image[*, *, i] = read_tiff(filePath, image_index = i)
    endfor

    print, 'readVteyeTiff.pro: Successfully read in file ', filePath

    return, image
end