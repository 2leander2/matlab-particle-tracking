function testReformIdl()
    % TESTREFORMIDL  Test the IDL reform function against MATLAB's squeeze function
    %
    %   TESTREFORMIDL() Tests the IDL reform function against MATLAB's squeeze function
    %   and compares the results.
    
    dbstop if error;
    addpath(genpath('../functions'));

    image = rand(3, 3, 3, 'single');
    reformed = squeeze(image(1,:,:));
    reformedIdl = idlCall("reform($1)", "idl", "../functions/idl/idlCall.pro", image(1,:,:));
    diff = abs(reformed - reformedIdl);
    assert(all(diff(:) == 0), ...
           'testReformIdl.m: Test failed. The two arrays are not equal.');
    fprintf('testReformIdl.m: Test passed\n');
end