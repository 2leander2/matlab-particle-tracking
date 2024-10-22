;+
; :Description:
;   This function writes a 3D array (x, y, z) to a TIFF file. It supports 8 and 16 bit images.
;   Adding support for other bit depths is trivial.
;
; :Arguments:
;   filePath: bidirectional, required, any
;     The path to the file to be written.
;   dataStack: bidirectional, required, any
;     The 3D array to be written.
;
;-
pro writeTiffStack, filePath, dataStack
    compile_opt idl2

    stackSize = size(dataStack)
    if (stackSize[0] ne 3) then begin
        message, 'readVteyeTiff.pro: Input data must be a 3D array.'
        return
    endif

    ; Write based on data type (https://www.nv5geospatialsoftware.com/docs/IDL_Data_Types.html)
    dataType = size(dataStack, /type)
    if (dataType eq 1) then begin
        write_tiff, filePath, dataStack[*, *, 0]

        nSlices = stackSize[3]
        for i = 1, nSlices - 1 do begin
            write_tiff, filePath, dataStack[*, *, i], /append
        endfor
    endif else if (dataType eq 12) then begin
        write_tiff, filePath, dataStack[*, *, 0], /short

        nSlices = stackSize[3]
        for i = 1, nSlices - 1 do begin
            write_tiff, filePath, dataStack[*, *, i], /short, /append
        endfor
    endif else begin
        message, 'readVteyeTiff.pro: Unsupported data type: ' + strtrim(dataType, 2)
    endelse

    print, 'readVteyeTiff.pro: TIFF stack written successfully!'
end