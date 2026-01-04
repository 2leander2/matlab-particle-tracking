function testWhereToMulti()
    dbstop if error;
    addpath(genpath('../functions'));

    dims2d = [4, 5];
    array2d = zeros(dims2d);
    indices2d = [0, 1, 4, 5, 19];

    disp('testWhereToMulti.m: Testing 2D array');
    [cM, rM, fM] = whereToMulti(array2d, indices2d);

    cmd = "call_wheretomulti($1, $2)";

    resIdl = idlCall(cmd, true, false, array2d, indices2d);
    disp('Size of resIdl:');
    disp(size(resIdl));

    cIdl = resIdl(1, :);
    rIdl = resIdl(2, :);

    assert(isequal(cM(:), cIdl(:)), 'Mismatch in Col (2D)');
    assert(isequal(rM(:), rIdl(:)), 'Mismatch in Row (2D)');
    assert(isempty(fM), 'Frame should be empty for 2D');

    dims3d = [4, 5, 3];
    array3d = zeros(dims3d);
    indices3d = [0, 1, 4, 20, 59];

    disp('testWhereToMulti.m: Testing 3D array');
    [cM, rM, fM] = whereToMulti(array3d, indices3d);

    cmd = "call_wheretomulti($1, $2)";
    resIdl = idlCall(cmd, true, false, array3d, indices3d);

    cIdl = resIdl(1, :);
    rIdl = resIdl(2, :);
    fIdl = resIdl(3, :);

    assert(isequal(cM(:), cIdl(:)), 'Mismatch in Col (3D)');
    assert(isequal(rM(:), rIdl(:)), 'Mismatch in Row (3D)');
    assert(isequal(fM(:), fIdl(:)), 'Mismatch in Frame (3D)');

    disp('testWhereToMulti.m: All tests passed');
end
