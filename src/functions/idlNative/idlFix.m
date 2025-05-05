function output = idlFix(input)
    % Convert input to int16
    input = double(input);
    input = fix(input);
    a = mod(input, 65536);
    a(a > 32767) = a(a > 32767) - 65536;
    output = int16(a);
end
