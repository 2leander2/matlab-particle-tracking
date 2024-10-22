;+
; :Description:
;   This function measures the runtime of the tracking function.
;
; :Returns: any
;
; :Arguments:
;   image: bidirectional, required, any
;     The image to be processed
;   lnoise: bidirectional, required, any
;     Bpass3d parameter
;   lobject: bidirectional, required, any
;     Bpass3d parameter
;
; :Return-value:
;   The runtime in seconds of the tracking function.
;
;-
function measureTrackingRuntime, image, lnoise, lobject
    compile_opt idl2

    tic = systime(1)

    imageBpassed = bpass3d(image, lnoise, lobject)
    ; TODO: add other tracking functions here

    toc = systime(1)

    return, toc - tic
end