function output = long(input)
    % Convert input to int32
    input = double(input);
    input = fix(input);
    a = mod(input, 2^32);
    a(a > 2147483647) = a(a > 2147483647) - 2^32;
    output = int32(a);
end
