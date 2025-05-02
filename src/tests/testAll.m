function testAll()
    % TESTALL  Run all tests
    %
    %   TESTALL() Runs all tests.

    testBpass3d();
    testBytscl();
    testConversionFunctions();
    testConvol();
    testFeature3d();
    testFover3d();
    testPlotHist();
    testReadVteyeTiff();
    testWriteTiffStack();
    fprintf("testAll.m: All tests passed\n");
end
