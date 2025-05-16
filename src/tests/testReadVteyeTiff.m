function testReadVteyeTiff()
    % TESTREADVTEYETIFFIDL  Tests the readVteyeTiff function against the IDL version.
    %
    %   TESTREADVTEYETIFFIDL() Tests the readVteyeTiff function with a test TIFF stack
    %   and checks if the IDL and MATLAB code produce the same results when reading a TIFF stack.

    dbstop if error;
    addpath(genpath('../functions'));

    tiffStack = '../../data/debug/images/timeseries_fewsteps/timeseries_fewsteps_t0001.tif';

    image = readVteyeTiff(tiffStack);
    imageIdl = idlCall(sprintf('read_vteye_tiff(''%s'')', relToAbsPath(tiffStack)), true, false);

    assert(isequal(image, imageIdl), ...
           'testReadVteyeTiffIdl.m: The read image is not the same as the idl written image.');
    disp('testReadVteyeTiffIdl.m: Test passed.');
end
