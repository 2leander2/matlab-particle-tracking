function testReformIdl()
    % ---------------------------------------------------------------------
    % Test MATLAB's squeeze function against IDL's reform function
    % Current observations:
    % - The results are identical.
    % ---------------------------------------------------------------------
    dbstop if error;
    image = rand(3, 3, 3, 'single');
    reformed = squeeze(image(1,:,:));
    reformedIdl = idlCall("reform(%1)", "idl", "../functions/idl/idlCall.pro", image(1,:,:));
    diff = abs(reformed - reformedIdl);
    assert(all(diff(:) == 0), ...
           'Test failed. The two arrays are not equal.');
    fprintf('Test passed\n');
end