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
;   diameter: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;   separation: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;   threshold: bidirectional, required, any
;     Placeholder docs for argument, keyword, or property
;
; :Return-value:
;   The runtime in seconds of the tracking function.
;
;-
function measureTrackingRuntime, image, lnoise, lobject, diameter, separation, threshold
    compile_opt idl2

    tic = systime(1)

    imageBpassed = bpass3d(image, lnoise, lobject)
    features = feature3d(imageBpassed, diameter, separation = separation, threshold = threshold)

    toc = systime(1)

    return, toc - tic
end
