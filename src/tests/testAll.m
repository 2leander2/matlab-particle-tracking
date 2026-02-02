function testAll()
    % TESTALL  Run all unit tests for the particle tracking codebase.
    %
    %   TESTALL() runs all test functions in the test suite to verify
    %   correctness and compatibility with the original IDL implementation.
    %   This function should be run after any major code changes to ensure
    %   that all core features remain numerically faithful.
    %
    %   Example: testAll();
    %
    %   See also TESTBPASS3D, TESTBYTSCL, TESTCONVERSIONFUNCTIONS,
    %   TESTCONVOL, TESTFEATURE3D, TESTFOVER3D, TESTPLOTHIST,
    %   TESTMSD, TESTREADVTEYETIFF, TESTTRACK, TESTUNIQ, TESTWRITETIFFSTACK

    testBpass3d();
    testBytscl();
    testConversionFunctions();
    testConvol();
    testEclip();
    testFeature3d();
    testFover3d();
    testGr3d();
    testMonotonic();
    testMsd();
    testPolint();
    testWhereToMulti();
    testExtractSsfKm();
    testSsfRefineKm();
    testPlotHist();
    testReadVteyeTiff();
    testTrack();
    testUniq();
    testWriteTiffStack();
    disp("testAll.m: All tests passed.");
end
