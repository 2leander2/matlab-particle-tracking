function output = uint(input)
    % Convert input to uint16
    input = double(input);
    input = fix(input);
    input = input + (input < 0) * 65536;
    output = mod(input, 65536);
    output = uint16(output);
end
