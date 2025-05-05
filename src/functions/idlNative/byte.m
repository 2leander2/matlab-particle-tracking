function output = byte(input)
    % Convert input to uint8
    input = double(input);
    input = fix(input);
    input = input + (input < 0) * 256;
    output = mod(input, 256);
    output = uint8(output);
end
