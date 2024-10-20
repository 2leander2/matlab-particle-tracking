function testConvIdl()
    % ---------------------------------------------------------------------
    % Test the IDL-like convolution function
    % Current observations:
    % - Both convolutions are off at most by 1e-6.
    % - This difference is negligible and likely due to floating point errors.
    % ---------------------------------------------------------------------
    dbstop if error;
    addpath(genpath('../functions'));
    for i = 1:100
        fprintf('Iteration: %d\n', i);
        fprintf('Testing XY convolution...\n');
        testXYConvIdlOnce();
        fprintf('Testing Z convolution...\n');
        testZConvIdlOnce();
    end
    fprintf('All tests passed.\n');
end

function testXYConvIdlOnce()
    image = rand(3, 3, 3, 'single');
    kernel = single([5, 5, 10]);
    tolerance = 1e-5;

    slice = image(:,:,1);

    convolved = idlLikeConv(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", "idl", "../functions/idl/idlCall.pro", slice, kernel);

    diff = abs(convolved - convolvedIdl);
    assert(all(diff(:) < tolerance), ...
           'Test failed. The two arrays are not equal.');
    fprintf('Test passed.\n');
end

function testZConvIdlOnce()
    image = rand(3, 3, 3, 'single');
    kernel = single([5, 5, 10]);
    tolerance = 1e-5;

    slice = squeeze(image(1,:,:));

    convolved = idlLikeConv(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", "idl", "../functions/idl/idlCall.pro", slice, kernel);

    diff = abs(convolved - convolvedIdl);
    assert(all(diff(:) < tolerance), ...
           'Test failed. The two arrays are not equal.');
    fprintf('Test passed.\n');
end

function convolved = idlLikeConv(image, kernel)
    [m, n] = size(image);
    kernel = flip(kernel);
    convolved = convn(image, kernel, 'valid');
    % Pad the image with zeros
    convolved = padarray(convolved, [floor((m-size(convolved,1))/2), floor((n-size(convolved,2))/2)], 0, 'both');
end