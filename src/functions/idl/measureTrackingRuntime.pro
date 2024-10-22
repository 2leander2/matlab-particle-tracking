;+
; :Returns: any
;
; :Arguments:
;   image: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;   lnoise: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;   lobject: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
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