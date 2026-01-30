function H = numhess(fun, x)
%NUMHESS  Simple central-difference Hessian approximation
%   H_ij ≈ d^2 f / dx_i dx_j

    x = x(:);
    n = numel(x);
    H = zeros(n,n);

    % Step size: scale with parameter magnitude
    h = 1e-5 * (1 + abs(x));

    f0 = fun(x);

    for i = 1:n
        ei = zeros(n,1); ei(i) = 1;

        % diagonal second derivative
        fp = fun(x + h(i)*ei);
        fm = fun(x - h(i)*ei);
        H(i,i) = (fp - 2*f0 + fm) / (h(i)^2);

        % off-diagonals
        for j = i+1:n
            ej = zeros(n,1); ej(j) = 1;

            fpp = fun(x + h(i)*ei + h(j)*ej);
            fpm = fun(x + h(i)*ei - h(j)*ej);
            fmp = fun(x - h(i)*ei + h(j)*ej);
            fmm = fun(x - h(i)*ei - h(j)*ej);

            Hij = (fpp - fpm - fmp + fmm) / (4*h(i)*h(j));
            H(i,j) = Hij;
            H(j,i) = Hij;
        end
    end
end