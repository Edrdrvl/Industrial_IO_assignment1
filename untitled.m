% ************************************************************* %
% File name: problem set 1
% Author(s): Mariane, Aude, Karita, Edoardo
% Date: 2026
% Description: Provides solutions to PS1 *
% * * *
% Inputs: imports-85.cvs and also internally generated. 
% ************************************************************* %

save('imports.mat','imports85');

clear
clc

%% Exercice #1 %%
% ************************************************************** % 
% 1 importing the data and matrix
% ************************************************************** %
load('imports.mat','imports85')

varsKeep = {'price','length','curbweight','enginesize','horsepower','citympg', ...
            'make','fueltype','aspiration','bodystyle','drivewheels'};

T = imports85(:,varsKeep);

numVars = {'price','length','curbweight','enginesize','horsepower','citympg'};
for i = 1:numel(numVars)
    v = numVars{i};
    if iscell(T.(v)) || isstring(T.(v))
        T.(v) = str2double(string(T.(v)));
    end
end

catVars = {'make','fueltype','aspiration','bodystyle','drivewheels'};
for i = 1:numel(catVars)
    v = catVars{i};
    if ~iscategorical(T.(v))
        T.(v) = categorical(T.(v));
    end
    T.(v) = grp2idx(T.(v));
end

T = rmmissing(T);

N = height(T);
X = [ones(N,1), T.length, T.curbweight, T.enginesize, T.horsepower, T.citympg];

pmed = median(T.price);
y = double(T.price > pmed);

[N,k] = size(X);

% ************************************************************** % 
% 2.A OLS and Standard Errors   
% ************************************************************** %

% Dimensions
N = size(X,1);
k = size(X,2);

% OLS estimates 
b_ols = (X' * X) \ (X' * y);

% Residuals
e = y - X*b_ols;

% Error variance (unbiased)
sig2 = (e'*e)/(N - k);

% Var-Cov matrix and standard errors
Vb     = sig2 * inv(X'*X);
sd_ols = sqrt(diag(Vb));

% t-statistics
t_stat = b_ols ./ sd_ols;

% Results table
names = ["const","length","curbweight","enginesize","horsepower","citympg"]';

ols_results = table(names, b_ols, sd_ols, t_stat, ...
    'VariableNames', {'Variable','Beta','StdErr','tStat'});

% ************************************************************** %
% 2.B Numerical OLS (SSR minimization) + Standard Errors
% ************************************************************** %

% Starting values
beta0 = zeros(k,1);

opts = optimoptions('fminunc', ...
    'Algorithm','quasi-newton', ...
    'FunctionTolerance',1e-12, ...
    'StepTolerance',1e-12, ...
    'MaxFunctionEvaluations',1e6, ...
    'MaxIterations',1e5, ...
    'Display','iter');

objfunc = @(b) ssrObj(b,y,X);

[b_num, SSR, exitflag, output, grad, H] = fminunc(objfunc, beta0, opts);

fprintf('exitflag: %d\n', exitflag);
fprintf('Iterations: %d\n', output.iterations);
fprintf('Best SSR: %.12g\n', SSR);


% ************************************************************** %
% 2.C Hessian
% ************************************************************** %

% For SSR objective, Hessian is approximately H = 2 X'X.
% The OLS covariance is: Var(b) = s^2 * (X'X)^{-1}.
% Using the usual unbiased s^2 = SSR/(N-k):
s2_unb = SSR/(N - k);
V_unb  = s2_unb * ((X'*X)\eye(k));
se_unb = sqrt(diag(V_unb));

s2_ml = SSR/N;
V_ml  = s2_ml * ((X'*X)\eye(k));
se_ml = sqrt(diag(V_ml));


V_fromH_unb = 2*s2_unb * (H\eye(k));
se_fromH_unb = sqrt(diag(V_fromH_unb));

names = ["const","length","curbweight","enginesize","horsepower","citympg"]';

tab_compare = table(names, b_ols, b_num, sd_ols, se_unb, se_fromH_unb, se_ml, ...
    'VariableNames', {'Variable','Beta_OLS','Beta_Num','SE_OLS','SE_Unbiased','SE_FromH_Unb','SE_ML'});
disp(tab_compare);


% ************************************************************** %
% 3. ML with normally distributed error
% ************************************************************** %

theta0 = [b_ols ; log(sig2)];     
opts = optimoptions('fminunc', ...
    'Algorithm','trust-region', ...                 
    'SpecifyObjectiveGradient',true, ...
    'HessianFcn','objective', ...
    'OptimalityTolerance',1e-12, ...
    'StepTolerance',1e-12, ...
    'Display','iter');

obj = @(th) nllNormalLin(th,y,X); 

[theta_hat, nll, exitflag, output, grad, H] = fminunc(obj, theta0, opts);

fprintf('exitflag: %d\n', exitflag);
fprintf('iterations: %d\n', output.iterations);
fprintf('best NLL: %.12g\n', nll);

% Unpack
beta_mle  = theta_hat(1:k);
sig2_mle  = exp(theta_hat(k+1));    

% --- Standard errors ---
% Observed information: Cov(theta_hat) = inv(H)
Vtheta = inv(H);
se_theta = sqrt(diag(Vtheta));

se_beta    = se_theta(1:k);
se_logsig2 = se_theta(k+1);

% Display (beta + SEs)
names = ["const","length","curbweight","enginesize","horsepower","citympg"]';
t_beta = beta_mle ./ se_beta;

mle_norm_table = table(names, beta_mle, se_beta, t_beta, ...
    'VariableNames', {'Variable','Beta_MLE','StdErr_MLE','tStat'});

disp(mle_norm_table);
fprintf('sigma^2 MLE: %.6g\n', sig2_mle);
fprintf('SE(log(sigma^2)): %.6g\n', se_logsig2);

% ************************************************************** %
% 4. Histogram Overlay
% ************************************************************** %

% Extract MLE parameters from Section 3
beta_mle = theta_hat(1:k);
sig2_mle = exp(theta_hat(k+1));
sig_mle  = sqrt(sig2_mle);

% Residuals
e = y - X*beta_mle;

% Standardized residuals
e_std = e ./ sig_mle;

% Fit normal distribution
pd = fitdist(e_std,'Normal');

x_pdf   = linspace(min(e_std), max(e_std), 200);
pdf_err = pdf(pd, x_pdf);

% Plot
figure
histogram(e_std,'Normalization','pdf')
hold on
line(x_pdf, pdf_err, 'LineWidth', 2)
hold off
xlabel('Standardized residuals')
ylabel('Density')
title('Residuals with fitted Normal pdf')
legend('Residual histogram','Fitted Normal pdf','Location','best')

% The main advantage of the LPM is its simplicity: OLS regression is 
% computationally simple and quick. In addition, the coefficients have a 
% direct interpretation as marginal effects. The drawbacks are: 
% Marginal effects do not depend on xi, which may give too large magnitude
% close to boundaries 0 and 1. Predicted probabilities might lie outside 
% the interval [0, 1]. 

% Next we will estimate a logit model. To do so, we suppose that the error
% terms follow a logistic distribution.

% ************************************************************** %
% 5. Logit MLE using fminsearch (Nelder–Mead)
% ************************************************************** %
X0 = b_ols;          % k-by-1 vector

options = optimset( ...
    'TolFun',1e-12, ...
    'TolX',1e-12, ...
    'MaxFunEvals',1e6, ...
    'MaxIter',1e5, ...
    'Display','iter');

objfunc = @(b) logitNLL_fminsearch(b, X, y);

[beta_hat, fval, exitFlag, output] = fminsearch(objfunc, X0, options);

fprintf('exitFlag: %d\n', exitFlag);
fprintf('The number of iterations was: %d\n', output.iterations);
fprintf('The best (min) NLL found was: %.12g\n', fval);

% --- Standard errors (approx): inverse of numerical Hessian of NLL ---
H = numhess(@(b) logitNLL_fminsearch(b, X, y), beta_hat);
V = inv(H);
se = sqrt(diag(V));
t  = beta_hat ./ se;

names = ["const","length","curbweight","enginesize","horsepower","citympg"]';
logit_fs_table = table(names, beta_hat, se, t, ...
    'VariableNames', {'Variable','Beta_Logit','StdErr','tStat'});
disp(logit_fs_table);




