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
    image = rand(3, 3, 3, 'single');
    kernel = single([5, 5, 10]);
    tolerance = 1e-5;

    slice = image(:, :, 1);

    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, slice, kernel);
    % TODO maybe use compareWithTolerance instead of abs
    diff = abs(convolved - convolvedIdl);
    assert(all(diff(:) < tolerance), ...
           'testConvol.m: Test failed. The two arrays are not equal.');
    fprintf('testConvol.m: Test passed.\n');
end

function testConvolZ()
    image = rand(3, 3, 3, 'single');
    kernel = single([5, 5, 10]);
    tolerance = 1e-5;

    slice = squeeze(image(1, :, :));

    convolved = convol(slice, kernel);
    convolvedIdl = idlCall("convol($1, $2)", false, slice, kernel);
    diff = abs(convolved - convolvedIdl);
    assert(all(diff(:) < tolerance), ...
           'testConvol.m: Test failed. The two arrays are not equal.');
    fprintf('testConvol.m: Test passed.\n');
end
