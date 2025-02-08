% x and y with default values 1 and 2

function test = params(x, y, z, w, o)
    arguments
        x (1, 1) {mustBeNumeric}
        y (1, 1) {mustBeNumeric}
        z double = 2
        w double = 3
        o double = 4
    end

    disp(x);
    disp(y);
    disp(z);

    test = x + y + z;
end

test = params(10, 20, o = 3);