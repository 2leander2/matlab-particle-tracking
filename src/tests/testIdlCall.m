function testIdlCall()
    tiffStackRaw = '../../data/test_tiff_stacks/read_test.tif';
    tiffStackBpassedIdl = '../../data/test_tiff_stacks_idl/write_test_bpass.tif';

    lnoise = [2, 1, 1];
    lobject = [15, 15, 9];

    addpath(genpath('../functions'));
    
    imagesRaw = readVteyeTiff(tiffStackRaw);
    imagesBpassedIdlBridge = idlCall("bpass3d(%1, %2, %3)", "idl", "../functions/idlCall.pro", imagesRaw, lnoise, lobject);
    imagesBpassedIdlBridge = uint16(imagesBpassedIdlBridge);

    imagesBpassedIdl = uint16(readVteyeTiff(tiffStackBpassedIdl));

    absDifference = abs(imagesBpassedIdl(:,:,1) - imagesBpassedIdlBridge(:,:,1));
    meanDifference = mean(absDifference(:));
    figure, surf(absDifference), shading 'interp';
    imshow(imagesBpassedIdlBridge(:,:,1));

    assert(meanDifference == 0, ...
           'Test failed. The output does not match the expected result within the specified tolerance. Mean difference: %f', ...
           meanDifference);

    fprintf('Test passed\n');
end