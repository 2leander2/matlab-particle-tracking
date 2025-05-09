function testUniq()
    dbstop if error;
    addpath(genpath('../functions'));
    numTests = 10;
    dataTypesToTest = {'single', 'double', 'int16'};

    for i = 1:numTests
        fprintf('testUniq.m: Iteration: %d\n', i);
        for j = 1:length(dataTypesToTest)
            dataType = dataTypesToTest{j};
            fprintf('testUniq.m: Testing data type: %s\n', dataType);
            testParameters(dataType);
        end
    end
    disp("testUniq.m: All tests passed.");
end

function testParameters(dataType)
    duplicates = rand(10000, 1) * 10;
    switch dataType
        case 'single'
            duplicates = single(duplicates);
        case 'double'
            duplicates = double(duplicates);
        case 'int16'
            duplicates = int16(duplicates);
        otherwise
            error('testUniq.m: Unsupported data type: %s', dataType);
    end
    unique = uniq(duplicates) - 1;
    uniqueIdl = idlCall("uniq($1)", false, false, duplicates);
    assert(isequal(unique, uniqueIdl), ...
           'testUniq.m: Assert failed. The two arrays are not equal.');

    unique = uniq(duplicates, idlSort(duplicates)) - 1;
    uniqueIdl = idlCall("uniq($1, $2)", false, false, duplicates, idlSort(duplicates) - 1);
    assert(isequal(unique, uniqueIdl), ...
           'testUniq.m: Assert failed. The two arrays are not equal.');

    duplicates = duplicates(idlSort(duplicates));
    unique = uniq(duplicates) - 1;
    uniqueIdl = idlCall("uniq($1)", false, false, duplicates);
    assert(isequal(unique, uniqueIdl), ...
           'testUniq.m: Assert failed. The two arrays are not equal.');

    disp('testUniq.m: Test passed');
end
