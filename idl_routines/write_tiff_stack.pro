pro write_tiff_stack, filename, data_stack
    ; Input:
    ;   filename - base name of the output TIFF file
    ;   data_stack - 3D array of size (512, 512, 144), 16-bit unsigned integers
    
    compile_opt idl2
    ; Check that the input data has the expected dimensions
    s = size(data_stack)
    if (s[0] ne 3) then begin
        print, 'Input data must be a 3D array.'
        return
    endif

    ; Write the first slice to the output file
    write_tiff, filename, data_stack[*,*,0], /short

    ; Get the number of slices in the third dimension
    n_slices = s[3]  ; 144
    for i = 1, n_slices - 1 do begin
        write_tiff, filename, data_stack[*,*,i], /short, /append
    endfor

    print, 'TIFF stack written successfully!'
end
