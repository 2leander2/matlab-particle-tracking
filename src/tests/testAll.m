function testAll()
    % TESTALL  Run all tests
    %
    %   TESTALL() Runs all tests.

    testBpass3d();
    testBpass3dIdl();
    testConvIdl();
    testReadVteyeTiff();
    testReadVteyeTiffIdl();
    testReformIdl();
    testWriteTiffStack();
    testWriteTiffStackIdl();
    fprintf("testAll.m: All tests passed\n");
end