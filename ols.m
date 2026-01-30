function ssr = ols(beta,y,X)
%OLS Sum of squared residuals for OLS estimation
    e = y - X*beta;
    ssr = e'*e;
end
