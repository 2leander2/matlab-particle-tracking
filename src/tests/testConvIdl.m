function testConvIdl()
    % TESTCONVIDL  Test the IDL-like convolution function
    %
    %   TESTCONVIDL() Tests the IDL-like convolution function with
    %   different parameters and compares the results with the IDL
    %   implementation.

    dbstop if error;
    addpath(genpath('../functions'));

    for i = 1:100
        fprintf('testConvIdl.m: Iteration: %d\n', i);
        fprintf('testConvIdl.m: Testing XY convolution...\n');
        testXYConvIdlOnce();
        fprintf('testConvIdl.m: Testing Z convolution...\n');
        testZConvIdlOnce();
    end
    fprintf('testConvIdl.m: All tests passed.\n');
end

function testXYConvIdlOnce()
    image = rand(3, 3, 3, 'single');
    kernel = single([5, 5, 10]);
    tolerance = 1e-5;

    slice = image(:, :, 1);

    convolved = idlLikeConv(slice, kernel);
    convolvedIdl = idlCall( ...
                           "convol($1, $2)", "idl", "../functions/idl/idlCall.pro", ...
                           false, slice, kernel);
    diff = abs(convolved - convolvedIdl);
    assert(all(diff(:) < tolerance), ...
           'testConvIdl.m: Test failed. The two arrays are not equal.');
    fprintf('testConvIdl.m: Test passed.\n');
end

function testZConvIdlOnce()
    image = rand(3, 3, 3, 'single');
    kernel = single([5, 5, 10]);
    tolerance = 1e-5;

    slice = squeeze(image(1, :, :));

    convolved = idlLikeConv(slice, kernel);
    convolvedIdl = idlCall( ...
                           "convol($1, $2)", "idl", "../functions/idl/idlCall.pro", ...
                           false, slice, kernel);
    diff = abs(convolved - convolvedIdl);
    assert(all(diff(:) < tolerance), ...
           'testConvIdl.m: Test failed. The two arrays are not equal.');
    fprintf('testConvIdl.m: Test passed.\n');
end

function convolved = idlLikeConv(image, kernel)
    [m, n] = size(image);
    kernel = flip(kernel);
    convolved = convn(image, kernel, 'valid');
    % Pad the image with zeros
    convolved = padarray(convolved, ...
                         [floor((m - size(convolved, 1)) / 2), ...
                          floor((n - size(convolved, 2)) / 2)], ...
                         0, 'both');
end
