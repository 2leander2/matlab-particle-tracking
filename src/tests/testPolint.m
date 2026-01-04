function testPolint()
    dbstop if error;
    addpath(genpath('../functions'));

    % Test case from IDL documentation
    xa = 0:9;
    ya = sin(xa);
    x = 2.5;

    disp('testPolint.m: Running comparison');
    [yMatlab, dyMatlab] = polint(xa, ya, x);

    resIdl = idlCall("call_polint($1, $2, $3)", true, false, xa, ya, x);
    disp(resIdl);
    yIdl = resIdl.Y;
    dyIdl = resIdl.DY;

    tolerance = 1e-5;

    assert(abs(yMatlab - yIdl) < tolerance, ...
           'Mismatch in y. MATLAB: %g, IDL: %g', yMatlab, yIdl);
    assert(abs(dyMatlab - dyIdl) < tolerance, ...
           'Mismatch in dy. MATLAB: %g, IDL: %g', dyMatlab, dyIdl);

    disp('testPolint.m: Test passed');
end
