function testConvIdl()
    dbstop if error;
    for i = 1:100
        testXYConvIdlOnce();
        testZConvIdlOnce();
    end
end

function testXYConvIdlOnce()
    image = rand(3, 3, 3, 'single');
    kernel = single([7.5, 7.5, 7.5]);

    addpath(genpath('../functions'));

    convolved = idlLikeConv(image(:,:,1), kernel);
    convolvedIdl = idlCall("convol(%1, %2)", "idl", "../functions/idlCall.pro", image(:,:,1), kernel);

    diff = abs(convolved - convolvedIdl);
    assert(all(diff(:) == 0), ...
           'Test failed. The two arrays are not equal.');
end

function testZConvIdlOnce()
    image = rand(3, 3, 3, 'single');
    kernel = single([7.5, 7.5, 7.5]);

    addpath(genpath('../functions'));

    convolved = idlLikeConv(image(:,:,1), kernel);
    convolvedIdl = idlCall("convol(%1, %2)", "idl", "../functions/idlCall.pro", squeeze(image(1,:,:)), kernel);

    diff = abs(convolved - convolvedIdl);
    assert(all(diff(:) == 0), ...
           'Test failed. The two arrays are not equal.');
end

function convolved = idlLikeConv(image, kernel)
    [m, n] = size(image);
    % Convolve the image with the kernel
    convolved = conv2(image, kernel, 'valid');
    % Pad the image with zeros
    convolved = padarray(convolved, [floor((m-size(convolved,1))/2), floor((n-size(convolved,2))/2)], 0, 'both');
end