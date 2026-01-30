function nll = logitNLL_fminsearch(beta, X, y)
% Negative log-likelihood for logit (Bernoulli)

    eta = X*beta;

    % Logistic CDF (closed form)
    p = 1 ./ (1 + exp(-eta));   % logistic function :contentReference[oaicite:2]{index=2}

    % Guard against log(0)
    p = min(max(p, 1e-12), 1-1e-12);

    % Negative log-likelihood
    nll = -sum( y.*log(p) + (1-y).*log(1-p) );
end
