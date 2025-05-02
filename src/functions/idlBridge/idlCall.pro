;+
; :Description:
;   This procedure is called by the MATLAB code to execute an IDL function
;   with serialized input arrays and to return the serialized output (HDF5).
;
; :Arguments:
;   idlRoutinesDir: bidirectional, required, any
;     The path to the directory containing the IDL routines.
;   inputFile: bidirectional, required, any
;     The path to the file with serialized input arrays.
;   outputFile: bidirectional, required, any
;     The path to the file to write the serialized output array.
;
;-
pro idlCall, idlRoutinesDir, inputFile, outputFile
    compile_opt idl2
    cd, idlRoutinesDir
    if inputFile ne '' then begin
        inputs = readInputFile(inputFile)
    endif

    if outputFile ne '' then begin
        result = FUNCTION_NAME(inputs) ; This is a "macro" that will be replaced by the actual IDL function name by MATLAB.
        writeOutputFile, outputFile, result
    endif else begin
        FUNCTION_NAME, inputs
    endelse
end

;+
; :Description:
;   This function reads in a HDF5 file and returns the input data as a list.
;
; :Returns: List<any>
;
; :Arguments:
;   inputFile: bidirectional, required, any
;     The path to the file to be read.
;
; :Return value:
;   The input data as a list.
;
;-
function readInputFile, inputFile
    compile_opt idl2
    info = file_info(inputFile)
    if info.size eq 0 then begin
        return, list()
    endif
    fileId = h5f_open(inputFile)
    rootId = h5g_open(fileId, '/')

    numDatasets = h5g_get_num_objs(rootId)

    inputs = list()

    for i = 0, numDatasets - 1 do begin
        datasetName = '/input' + strtrim(i + 1, 2)

        datasetId = h5d_open(fileId, datasetName)

        data = h5d_read(datasetId)
        if n_elements(data) eq 1 then begin
            data = data[0]
        endif
        inputs.add, data

        h5d_close, datasetId
    endfor

    h5g_close, rootId
    h5f_close, fileId

    return, inputs
end

;+
; :Description:
;   This function writes the output data to a HDF5 file.
;
; :Arguments:
;   outputFile: bidirectional, required, any
;     The path to the file to be written.
;   outputData: bidirectional, required, any
;     The data to be written.
;
;-
pro writeOutputFile, outputFile, outputData
    compile_opt idl2
    if size(outputData, /n_dimensions) eq 0 then begin
        dataToWrite = [outputData]
        dims = [1]
    endif else begin
        dataToWrite = outputData
        dims = size(outputData, /dimensions)
    endelse

    fileId = h5f_create(outputFile)
    datatypeId = h5t_idl_create(dataToWrite)
    dataspaceId = h5s_create_simple(dims)
    datasetId = h5d_create(fileId, '/output', datatypeId, dataspaceId)

    h5d_write, datasetId, dataToWrite

    h5d_close, datasetId
    h5s_close, dataspaceId
    h5t_close, datatypeId
    h5f_close, fileId
end