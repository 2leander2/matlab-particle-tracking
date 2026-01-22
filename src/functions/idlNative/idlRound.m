function output = idlRound(input)
    % idlRound - Mimics IDL's ROUND function (Banker's rounding)
    % Rounds to nearest integer. Ties (0.5) are rounded to the nearest EVEN integer.

    input = double(input);
    output = round(input); % MATLAB's round (nearest, ties away from zero)

    isHalf = abs(input - floor(input) - 0.5) < eps(input);
    mask = isHalf & (mod(output, 2) ~= 0);

    output(mask & (input > 0)) = output(mask & (input > 0)) - 1;
    output(mask & (input < 0)) = output(mask & (input < 0)) + 1;

    output = int32(output);
end
