function testConvol()
    dbstop if error;
    addpath(genpath('../functions'));

    for i = 1:100
        fprintf('testConvol.m: Iteration: %d\n', i);
        fprintf('testConvol.m: Testing XY convolution...\n');
        testConvolXY();
        fprintf('testConvol.m: Testing Z convolution...\n');
        testConvolZ();
    end
    fprintf('testConvol.m: All tests passed.\n');
end

function testConvolXY()
    image = rand(500, 500, 1, 'single');
    slice = image(:, :, 1);

    % Test with row vector kernel
    kernel = single([5, 5, 10]);
    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, false, slice, kernel);
    assert(isequal(convolved, convolvedIdl), ...
           'testConvol.m: Test failed. The two arrays are not equal.');

    % Test with column vector kernel
    kernel = single([5; 5; 10]);
    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, false, slice, kernel);
    assert(isequal(convolved, convolvedIdl), ...
           'testConvol.m: Test failed. The two arrays are not equal.');

    fprintf('testConvol.m: Test passed.\n');
end

function testConvolZ()
    image = rand(500, 500, 100, 'single');
    slice = squeeze(image(1, :, :));

    % Test with row vector kernel
    kernel = single([5, 5, 10]);
    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, false, slice, kernel);
    assert(isequal(convolved, convolvedIdl), ...
           'testConvol.m: Test failed. The two arrays are not equal.');

    % Test with column vector kernel
    kernel = single([5; 5; 10]);
    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, false, slice, kernel);
    assert(isequal(convolved, convolvedIdl), ...
           'testConvol.m: Test failed. The two arrays are not equal.');

    fprintf('testConvol.m: Test passed.\n');
end
