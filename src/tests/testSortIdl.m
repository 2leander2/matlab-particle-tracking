function testSortIdl()
    dbstop if error;
    addpath(genpath('../functions'));
    
    numTests = 10;
    totalMatchCount = 0;
    
    for i = 1:numTests
        unsorted = randi([1, 100], 1, 100);
        sorted = qsort(unsorted, @(x,y) y-x);
        sortedIdl = idlCall("sort($1)", "idl", "../functions/idl/idlCall.pro", unsorted)' + 1;
        
        matchCount = sum(sorted == sortedIdl);
        totalMatchCount = totalMatchCount + matchCount;
    end
    
    averageMatchCount = totalMatchCount / numTests;
    fprintf("Average match count over %d tests: %.2f\n", numTests, averageMatchCount);
    
    assert(averageMatchCount == 100, "Average match count is not 100. Tests failed.");
    disp("testSortIdl.m: All tests passed");
end
