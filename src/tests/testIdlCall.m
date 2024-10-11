function testIdlCall()
    tiffStackRaw = '../../data/test_tiff_stacks/write_test.tif';
    tiffStackBpassedIdl = '../../data/test_tiff_stacks_idl/write_test_bpass.tif';

    lnoise = [1, 1, 1];
    lobject = [7.5, 7.5, 7.5];

    addpath(genpath('../functions'));

    imagesBpassedIdl = readVteyeTiff(tiffStackBpassedIdl);

    imagesRaw = readVteyeTiff(tiffStackRaw);
    imagesRaw = single(imagesRaw);
    imagesBpassedIdlBridge = idlCall("bpass3d(%1, %2, %3)", "idl", "../functions/idlCall.pro", imagesRaw, lnoise, lobject);
    imagesBpassedIdlBridge = uint16(imagesBpassedIdlBridge);

    absDifference = abs(imagesBpassedIdl(:) - imagesBpassedIdlBridge(:));
    maxDifference = max(absDifference);

    assert(maxDifference <= 0, ...
           'Test failed. The output does not match the expected result within the specified tolerance. Maximum difference: %f', ...
           maxDifference);

    fprintf('Test passed\n');
end