pro idlCall, functionName, inputFiles
    compile_opt idl2
    ; ----------------------------------------------------------------------------
    ; This procedure is called by the MATLAB code to execute an IDL function
    ; with serialized input arrays and to return the serialized output.
    ; TODO; add non-array input support
    ;
    ; Inputs:
    ;   functionName: The name of the IDL function to call (string).
    ;   inputFiles: A list of temporary files with serialized input arrays (string array).
    ; Outputs:
    ;   Serialized output array is printed to stdout for MATLAB to capture.
    ; ----------------------------------------------------------------------------
    
    numArgs = n_elements(inputFiles)
    inputs = list()
    
    ; Read and deserialize each input file
    for i = 1, numArgs - 1 do begin
        serializedInput = readFileAsBytes(inputFiles[i])
        arr = deserializeArr(serializedInput)
        inputs.add, arr
    endfor

    ; Call the IDL function using call_function with the deserialized inputs
    result = FUNCTION_NAME(ARRAY_INPUTS)

    ; Serialize the output result and write to file
    serializedOutput = serializeArr(result)
    openw, unit, inputFiles[0], /get_lun
    writeu, unit, serializedOutput
    close, unit

    free_lun, unit
end

function readFileAsBytes, fileName
    compile_opt idl2
    openr, unit, fileName, /get_lun
    fileBytes = bytarr((fstat(unit)).size)
    readu, unit, fileBytes
    free_lun, unit
    return, fileBytes
end

function serializeArr, arr
    compile_opt idl2
    dataType = byte(size(arr, /type))
    numDims = byte(size(arr, /n_dim))
    dimSizes = ulong(size(arr, /dim))
    dimSizes = convertArrType(dimSizes, 13, 1, bitSizeFromDataType(13))
    arrBytes = convertArrType(arr, dataType, 1, bitSizeFromDataType(dataType))
    return, [dataType, numDims, dimSizes, arrBytes]
end

function deserializeArr, byteStream
    compile_opt idl2
    idx = 0

    ; First byte: data type
    dataType = byteStream[idx]
    idx = idx + 1

    ; Second byte: number of dimensions
    numDims = byteStream[idx]
    idx = idx + 1

    ; Next bytes: dimensions of the array (each is a 4-byte unsigned integer)
    dimSizes = lonarr(numDims)
    dimSizes = convertArrType(byteStream[idx:idx+numDims*4-1], 1, 13, bitSizeFromDataType(13))
    idx = idx + numDims * 4

    ; Remaining bytes: the actual data of the array
    arrBytes = byteStream[idx:*]
    arr = bytesToArr(arrBytes, dataType, dimSizes)
    
    return, arr
end

; ----------------------------------------------------------------------------
; Byte conversion Helper functions
; Reference: https://www.nv5geospatialsoftware.com/Learn/Blogs/Blog-Details/internal-convert-4-four-bytes-to-1-one-float
; ----------------------------------------------------------------------------

function bytesToArr, arrBytes, dataType, dimSizes
    compile_opt idl2
    case dataType of
        1: arr = byte(arrBytes) ; uint8
        2: arr = convertArrType(arrBytes, 1, 2, bitSizeFromDataType(2)) ; int16
        3: arr = convertArrType(arrBytes, 1, 12, bitSizeFromDataType(12)) ; uint16
        4: arr = convertArrType(arrBytes, 1, 3, bitSizeFromDataType(3)) ; int32
        5: arr = convertArrType(arrBytes, 1, 13, bitSizeFromDataType(13)) ; uint32
        6: arr = convertArrType(arrBytes, 1, 14, bitSizeFromDataType(14)) ; int64
        7: arr = convertArrType(arrBytes, 1, 15, bitSizeFromDataType(15)) ; uint64
        8: arr = convertArrType(arrBytes, 1, 4, bitSizeFromDataType(4)) ; float
        9: arr = convertArrType(arrBytes, 1, 5, bitSizeFromDataType(5)) ; double
        else: message, 'Unsupported data type for deserialization'
    endcase
    arr = reform(arr, dimSizes)
    return, arr
end

function convertArrType, arr, fromType, toType, bitSize
    compile_opt idl2

    n = n_elements(arr)
    
    if fromType eq 1 then begin
        ; Converting from byte array to numeric array
        n = n / bitSize
        resultArr = make_array(n, type=toType)
        for i = 0L, n - 1 do begin
            resultArr[i] = fix(arr[i*bitSize:i*bitSize+bitSize-1], 0, type = toType)
        endfor
    endif else begin
        ; Converting from numeric array to byte array
        resultArr = bytarr(n * bitSize)
        for i = 0L, n - 1 do begin
            resultArr[i*bitSize:(i+1)*bitSize-1] = fix(arr[i], 0, bitSize, type = 1)
        endfor
    endelse

    return, resultArr
end

function bitSizeFromDataType, dataType
    compile_opt idl2
    case dataType of
        1: bitSize = 1 ; uint8
        2: bitSize = 2 ; int16
        12: bitSize = 2 ; uint16
        3: bitSize = 4 ; int32
        13: bitSize = 4 ; uint32
        14: bitSize = 8 ; int64
        15: bitSize = 8 ; uint64
        4: bitSize = 4 ; float
        5: bitSize = 8 ; double
        else: message, 'Unsupported data type for serialization'
    endcase
    return, bitSize
end