function [result, count] = eclip(data, f1, f2, f3, f4, f5, f6, varargin)
    p = inputParser;
    addParameter(p, 'invert', false);
    addParameter(p, 'wherevar', false);
    addParameter(p, 'old', false);
    parse(p, varargin{:});
    invert = p.Results.invert;
    wherevar = p.Results.wherevar;
    old = p.Results.old;

    result = data;
    wall = long(size(data, 2));
    keep = wall;

    somethingleft = true;
    cont = true;

    % Could extract all of these into a single function.
    % For now, keep it like the original code.
    s = size(f1);
    if s(2) == 3 && cont
        w = find((result(f1(1), :) >= f1(2)) && (result(f1(1), :) <= f1(3)));
        nw = numel(w);

        if nw > 0
            somethingleft = true;
            cont = true;
            result = data(:, w);

            keep = keep(w);
        elseif old
            somethingleft = false;
            cont = true;
            result = data;
            keep = wall;
        else
            cont = false;
            somethingleft = false;
        end
    end

    s = size(f2);
    if s(2) == 3 && cont
        w = find((result(f2(1), :) >= f2(2)) && (result(f2(1), :) <= f2(3)));
        nw = numel(w);

        if nw > 0
            somethingleft = true;
            cont = true;
            result = result(:, w);

            keep = keep(w);
        elseif old
            somethingleft = false;
            cont = true;
            result = data;
            keep = wall;
        else
            cont = false;
            somethingleft = false;
        end
    end

    s = size(f3);
    if s(2) == 3 && cont
        w = find((result(f3(1), :) >= f3(2)) && (result(f3(1), :) <= f3(3)));
        nw = numel(w);

        if nw > 0
            somethingleft = true;
            cont = true;
            result = result(:, w);

            keep = keep(w);
        elseif old
            somethingleft = false;
            cont = true;
            result = data;
            keep = wall;
        else
            cont = false;
            somethingleft = false;
        end
    end

    s = size(f4);
    if s(2) == 3 && cont
        w = find((result(f4(1), :) >= f4(2)) && (result(f4(1), :) <= f4(3)));
        nw = numel(w);

        if nw > 0
            somethingleft = true;
            cont = true;
            result = result(:, w);

            keep = keep(w);
        elseif old
            somethingleft = false;
            cont = true;
            result = data;
            keep = wall;
        else
            cont = false;
            somethingleft = false;
        end
    end

    s = size(f5);
    if s(2) == 3 && cont
        w = find((result(f5(1), :) >= f5(2)) && (result(f5(1), :) <= f5(3)));
        nw = numel(w);

        if nw > 0
            somethingleft = true;
            cont = true;
            result = result(:, w);

            keep = keep(w);
        elseif old
            somethingleft = false;
            cont = true;
            result = data;
            keep = wall;
        else
            cont = false;
            somethingleft = false;
        end
    end

    s = size(f6);
    if s(2) == 3 && cont
        w = find((result(f6(1), :) >= f6(2)) && (result(f6(1), :) <= f6(3)));
        nw = numel(w);

        if nw > 0
            somethingleft = true;
            cont = true;
            result = result(:, w);

            keep = keep(w);
        elseif old
            somethingleft = false;
            cont = true;
            result = data;
            keep = wall;
        else
            cont = false;
            somethingleft = false;
        end
    end

    empty = zeros(size(data, 2), 1);
    empty(:) = -1;

    temp = long(size(data, 1));
    temp(keep) = -1;
    % Look into this
    inversekeep = find(temp >= 1);

    if somethingleft && invert
        result = data(:, inversekeep);
        wh = inversekeep;
    elseif somethingleft && ~invert
        wh = keep;
    elseif (~somethingleft && invert) || (~somethingleft && old)
        result = data;
        wh = wall;
    elseif (~somethingleft && ~invert) || (~somethingleft && ~old)
        result = empty;
        wh = wall;
    end

    if wh(1) == -1
        count = 0;
    else
        count = numel(wh);
    end

    if wherevar
        result = wh;
    end
end
