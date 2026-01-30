function [nll, g, H] = nllNormalLin(theta, y, X)
%NLLNORMALLIN Negative log-likelihood, gradient, Hessian
% Model: y = X*beta + e, e ~ N(0, sig2 I)
% theta = [beta ; log(sig2)]

    [N,k] = size(X);

    beta    = theta(1:k);
    logsig2 = theta(k+1);
    sig2    = exp(logsig2);

    e = y - X*beta;

    % Negative log-likelihood
    nll = 0.5*N*log(2*pi) + 0.5*N*log(sig2) + 0.5*(e'*e)/sig2;

    % Always assign gradient and Hessian (because fminunc will ask for them)
    g = zeros(k+1,1);

    % Gradient
    g(1:k)   = -(X'*e)/sig2;
    g(k+1)   = 0.5*N - 0.5*(e'*e)/sig2;

    % Hessian
    H = zeros(k+1,k+1);

    H(1:k,1:k) = (X'*X)/sig2;     % d2/d beta d beta'
    H(1:k,k+1) = (X'*e)/sig2;     % d2/d beta d log(sig2)
    H(k+1,1:k) = H(1:k,k+1)';     % symmetry
    H(k+1,k+1) = 0.5*(e'*e)/sig2; % d2/d log(sig2)^2
end
