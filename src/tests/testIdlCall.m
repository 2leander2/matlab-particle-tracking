function testIdlCall()
    kernel = [1, 2, 3];
    images = 3 * ones(512, 512, 144);
    idlResult = idlCall("convol(%1, %2)", "idl", "../functions/idlCall.pro", kernel, images);
    disp(idlResult);
    % TODO: compare idlResult with expected result
end