function testAll()
    % TESTALL  Run all tests
    %
    %   TESTALL() Runs all tests.

    testBpass3d();
    testBpass3dIdl();
    testBytscl();
    testConversionFunctions();
    testConvIdl();
    testFeature3d();
    testFover3d();
    testReadVteyeTiff();
    testReadVteyeTiffIdl();
    testWriteTiffStack();
    testWriteTiffStackIdl();
    fprintf("testAll.m: All tests passed\n");
end