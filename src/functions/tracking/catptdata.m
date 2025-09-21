function alldata = catptdata(featuresDir)
    f = dirSorted(featuresDir);
    nf = length(f);
    if nf == 0
        error('catptdata.m: No files found');
    end
    flag = false;
    count = int32(0);
    for i = 1:nf
        if ~contains(f(i).name, ".mat")
            warning('ept3d.m: File %s is not a %s file, skipping', f(i).name, ".mat");
            continue
        end
        fprintf('catptdata.m: Processing %s\n', f(i).name);
        fnamei = fullfile(f(i).folder, f(i).name);
        featdat = load(fnamei).data;
        if numel(featdat) > 4
            nparticles = numel(featdat(1, :));
            d = zeros(1, nparticles) + i;

            featdat = [featdat; d];
            if ~flag
                flag = true;
                nel = numel(featdat(:, 1));
                num = nparticles * nf * 1.2;
                alldata = zeros(nel, long(num));
            end
            if (count + nparticles) < num - 10
                alldata(:, count + 1:count + nparticles) = featdat;
                count = count + nparticles;
            else
                temp = zeros(nel, nparticles * 10);
                num = num + nparticles * 10;
                alldata = [alldata, temp];
                alldata(:, count + 1:count + nparticles) = featdat;
                count = count + nparticles;
            end
        end
    end
    alldata = alldata(:, 1:count);
end
