pro idlCall, functionName, inputFiles
    compile_opt idl2
    ; ----------------------------------------------------------------------------
    ; This procedure is called by the MATLAB code to execute an IDL function
    ; with serialized input arrays and to return the serialized output.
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
    for i = 0, numArgs - 1 do begin
        serializedInput = readFileAsBytes(inputFiles[i])
        arr = deserializeArr(serializedInput)
        inputs.add, arr
    endfor

    ; Call the IDL function using call_function with the deserialized inputs
    result = call_function(functionName, inputs.toArray())

    ; Serialize the output result and write to file
    serializedOutput = serializeArr(result)
    openw, unit, 'C:\Users\Leand\Documents\repos\matlab-particle-tracking\src\functions\test_output.txt', /get_lun
    writeu, unit, serializedOutput
    close, unit

    free_lun, unit
end

function readFileAsBytes, fileName
    compile_opt idl2
    ; ----------------------------------------------------------------------------
    ; Helper function to read a binary file as a byte array.
    openr, unit, fileName, /get_lun, /f77_unformatted
    fileBytes = bytarr((fstat(unit)).size)
    readu, unit, fileBytes
    free_lun, unit
    return, fileBytes
end

function serializeArr, arr
    compile_opt idl2
    ; ----------------------------------------------------------------------------
    ; Helper function to serialize an IDL array into a byte array.
    dataType = size(arr, /type)
    numDims = size(arr, /n_dim)
    dimSizes = size(arr, /dim)

    ; First byte: data type
    byteStream = byte(dataType, 0)

    ; Second byte: number of dimensions
    byteStream = [byteStream, byte(numDims)]

    ; Next bytes: dimensions of the array (each is a 4-byte unsigned integer)
    for i = 0, numDims - 1 do begin
        byteStream = [byteStream, uint32ToBytes(dimSizes[i])]
    endfor

    ; Remaining bytes: data values in the array
    arrBytes = arrToBytes(arr, dataType)
    byteStream = [byteStream, arrBytes]

    return, byteStream
end

function arrToBytes, arr, dataType
    compile_opt idl2
    ; ----------------------------------------------------------------------------
    ; Helper function to convert an array to a byte array based on its data type.
    case dataType of
        4: return, uint8(arr)       ; int16
        5: return, uint8(arr)       ; int32
        9: return, uint8(arr)       ; float
        12: return, uint8(arr)      ; double
        1: return, uint8(arr)       ; byte
        2: return, uint8(arr)       ; int8
        3: return, uint8(arr)       ; uint16
        6: return, uint8(arr)       ; uint32
        13: return, uint8(arr)      ; uint64
        else: message, 'Unsupported data type for serialization'
    endcase
end

function deserializeArr, byteStream
    compile_opt idl2
    ; ----------------------------------------------------------------------------
    ; Helper function to deserialize a byte stream into an IDL array.
    idx = 0

    ; First byte: data type
    dataType = byteStream[idx]
    idx = idx + 1

    ; Second byte: number of dimensions
    numDims = byteStream[idx]
    idx = idx + 1

    ; Next bytes: dimensions of the array (each is a 4-byte unsigned integer)
    dimSizes = lonarr(numDims)
    for i = 0, numDims - 1 do begin
        dimSizes[i] = bytesToUint32(byteStream[idx:idx+3])
        idx = idx + 4
    endfor

    ; Remaining bytes: the actual data of the array
    arrBytes = byteStream[idx:*]
    arr = bytesToArr(arrBytes, dataType, dimSizes)
    
    return, arr
end

function bytesToArr, arrBytes, dataType, dimSizes
    compile_opt idl2
    ; ----------------------------------------------------------------------------
    ; Helper function to convert a byte array to an IDL array based on its data type.
    
    ; Determine the array based on the data type and reshape it with the dimensions
    case dataType of
        4: arr = int16(arrBytes)   ; int16
        5: arr = int32(arrBytes)   ; int32
        9: arr = float(arrBytes)   ; float
        12: arr = double(arrBytes) ; double
        1: arr = byte(arrBytes)    ; byte
        2: arr = int8(arrBytes)    ; int8
        3: arr = uint16(arrBytes)  ; uint16
        6: arr = uint32(arrBytes)  ; uint32
        13: arr = uint64(arrBytes) ; uint64
        else: message, 'Unsupported data type for deserialization'
    endcase

    ; Reshape the array to the specified dimensions
    arr = reform(arr, dimSizes)

    return, arr
end

function bytesToUint32, byteArr
    compile_opt idl2
    ; ----------------------------------------------------------------------------
    ; Helper function to convert a 4-byte array to a 32-bit unsigned integer.
    return, fix(uint32(byteArr[0]) + (uint32(byteArr[1]) * 2^8) + (uint32(byteArr[2]) * 2^16) + (uint32(byteArr[3]) * 2^24))
end

function uint32ToBytes, intVal
    compile_opt idl2
    ; ----------------------------------------------------------------------------
    ; Helper function to convert a 32-bit unsigned integer to a 4-byte array.
    byteArr = bytarr(4)
    byteArr[0] = byte(intVal and 255)
    byteArr[1] = byte((intVal and 65280) / 256)
    byteArr[2] = byte((intVal and 16711680) / 65536)
    byteArr[3] = byte((intVal and 4278190080) / 16777216)
    return, byteArr
end