function testConvol()
    dbstop if error;
    addpath(genpath('../functions'));

    numIterations = 10;

    for i = 1:numIterations
        fprintf('testConvol.m: Iteration: %d\n', i);
        disp('testConvol.m: Testing XY convolution...');
        testConvolXY();
        disp('testConvol.m: Testing Z convolution...');
        testConvolZ();
    end
    disp('testConvol.m: All tests passed.');
end

function testConvolXY()
    image = rand(512, 286, 100, 'single') * 100;
    slice = image(:, :, 1);

    % Test with row vector kernel
    kernel = [single(1:15), single(16), single(15:-1:1)] / 100;
    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, false, slice, kernel);
    assert(isequal(convolved, convolvedIdl), ...
           'testConvol.m: Test failed. The two arrays are not equal.');
    % Test with column vector kernel
    kernel = single(1:31)';
    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, false, slice, kernel);
    assert(isequal(convolved, convolvedIdl), ...
           'testConvol.m: Test failed. The two arrays are not equal.');

    disp('testConvol.m: Test passed.');
end

function testConvolZ()
    image = rand(512, 512, 100, 'single');
    slice = squeeze(image(1, :, :));

    % Test with row vector kernel
    kernel = single(1:19);
    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, false, slice, kernel);
    assert(isequal(convolved, convolvedIdl), ...
           'testConvol.m: Test failed. The two arrays are not equal.');

    % Test with column vector kernel
    kernel = single(1:19)';
    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, false, slice, kernel);
    assert(isequal(convolved, convolvedIdl), ...
           'testConvol.m: Test failed. The two arrays are not equal.');

    disp('testConvol.m: Test passed.');
end
