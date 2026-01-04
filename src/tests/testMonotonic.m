function testMonotonic()
    dbstop if error;
    addpath(genpath('../functions'));

    arr1 = [1, 2, 3, 4, 5];
    runTest(arr1, [], 'Strictly increasing');

    arr2 = [5, 4, 3, 2, 1];
    runTest(arr2, [], 'Strictly decreasing');

    arr3 = [1, 2, 2, 3];
    runTest(arr3, [], 'Non-monotonic (flat)');

    arr4 = [1, 3, 2, 4];
    runTest(arr4, [], 'Non-monotonic (fluctuating)');

    condition = 0.5;
    runTest(arr3, condition, 'With condition');

    disp('testMonotonic.m: All tests passed');
end

function runTest(array, condition, testName)
    disp(['Running test: ' testName]);

    if isempty(condition)
        resMatlab = monotonic(array);
        resIdl = idlCall("monotonic($1)", true, false, array);
    else
        resMatlab = monotonic(array, 'condition', condition);
        resIdl = idlCall("monotonic($1, condition=$2)", true, false, array, condition);
    end

    assert(logical(resIdl) == resMatlab, ...
           'Mismatch in %s. MATLAB: %d, IDL: %d', testName, resMatlab, resIdl);
end
