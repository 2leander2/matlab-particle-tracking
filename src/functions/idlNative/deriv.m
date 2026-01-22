function d = deriv(y)
    n = length(y);
    d = zeros(size(y), 'like', y);

    if n < 3
        if n == 2
            d(1) = y(2) - y(1);
            d(2) = y(2) - y(1);
        else
            d = 0;
        end
        return
    end

    d(2:n - 1) = (y(3:n) - y(1:n - 2)) / 2;
    d(1) = (-3 * y(1) + 4 * y(2) - y(3)) / 2;
    d(n) = (y(n - 2) - 4 * y(n - 1) + 3 * y(n)) / 2;
end
