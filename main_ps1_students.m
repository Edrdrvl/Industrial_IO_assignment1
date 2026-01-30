% ************************************************************* %
% File name: problem set 1
% Author(s): Daniel Herrera-Araujo
% Date: 2026
% Description: Provides solutions to PS1 *
% * * *
% Inputs: imports-85.cvs and also internally generated. 
% ************************************************************* %

clear
clc

%% Exercice #1 %%
% Save the imports85 table to a MAT-file

save('imports.mat', 'imports85');

% Clear workspace to verify loading
clear imports85

% Load the MAT-file
load('imports.mat')

% Verify size and type
whos imports85

% Import dataset : imports-85.cvs using in-house matlab import commands and
% then save it to imports.mat

% Upload the imports.mat
load()

% Create a X, a Nx6 matrix with length, curb-weight, engine-size, horsepower, 
% city-mpg and price as colummns. Use the grp2idx command to transform
% categorical variables into numerical ones. Do not forget to include a
% constant.

X = [ ]; 

% From the new database remove NAN with rmmissing() command.

X = ; 

% Suppose that we only have access to a pricing variable with reduced 
% information. Construct a dichotomous pricing variable equal to one if the
% price is above the median, and zero otherwise. You will need to make sure
% that the price and covariates have the same dimension 

y =  ;
y =  ;

%% #Reg1 Estimate an OLS model using the analytical formula. 
% The estimation should include the standard deviation, and t-statistics 
% along with an interpretation of each. 
N =  
b_ols = 
err = 

sig2 =  
var =  
sd_ols =  
t_stat =  
ols_results = [b_ols sd_ols t_stat]

%% #Reg2 estimate the model using by minimizing the sum of squared residuals 
options = optimoptions('fminunc',...
    'TolFun',1e-12,...
    'MaxFunEvals',1e10,...
    'MaxIter',1e10,...
    'TolX',1e-12,...
    'Display','iter');

%starting values 
X0 =  ;
objfunc =@(x) ols(x,y,X);
[b_ml,fval,exitflag,output,grad1,hessian] = fminunc(objfunc,X0,options);
fprintf('The number of iterations was : %d\n', output.iterations);
fprintf('The best function value found was : %g\n', fval);

%computing the standard errors: a property of ML is that, for a correctly
%specified ML, the inverse of the Hessian equals the var-cor matrix.
invH = 
std_ml1 =  
std_ml2 =  
ml_results1 =  
ml_results2 =  
ols_results =  

%compare the results from the OLS and ML results. The coefficients are
%identical, but the standard errors are not the same. This comes from the
%fact that the model is not correctly specified.

%% #Reg3 estimate the model using by MLE
%residuals with a correctly specified model 
%starting values 
options = optimoptions('fminunc',...
    'TolFun',1e-12,...
    'MaxFunEvals',1e10,...
    'MaxIter',1e10,...
    'TolX',1e-12,...
    'Display','iter');

X0 =  ;
objfunc =@(x) mlnorm(x,y,X);
[b_mlcs,fval,exitflag,output,grad2,hessian] = fminunc(objfunc,X0,options);
fprintf('The number of iterations was : %d\n', output.iterations);
fprintf('The best function value found was : %g\n', fval);

%computing standard errors 
std_mlcs =  
mlcs_results = [ 


%comparing results
ols_results
ml_results1
ml_results2
mlcs_results


%% Overlay a histogram of the error terms and the pdf of a normal distribution
% using as standard deviation the one that is estimated using the MLE
% results. You will need to first generate the error term (use
% the coefficients from the MLE. To generate the histogram use
% the histogram() command. Use the fitdist() command to fit a normal 
% distribution to the error term. Please comment the results.  
% Why is linear probability model not suited ?

err =  
fitd = fitdist ;
x_pdf =  
pdf_err = pdf;

% Set up the figure space using figure
figure

% Add sequentially the histogram and then the fitted normal distrubtion.
% you can use the command line(). 
histogram 
line(x_pdf,pdf_err)


% The main advantage of the LPM is its simplicity: OLS regression is 
% computationally simple and quick. In addition, the coefficients have a 
% direct interpretation as marginal effects. The drawbacks are: 
% Marginal effects do not depend on xi, which may give too large magnitude
% close to boundaries 0 and 1. Predicted probabilities might lie outside 
% the interval [0, 1]. 

% Next we will estimate a logit model. To do so, we suppose that the error
% terms follow a logistic distribution.


%% #Reg4 Estimate the Logit model with fminsearch
% You can proceed by creating a function that calculates  the cumulative 
% for a logitic model distribution function (or just exploit the closed form 
% formula of the cumulative function of a logit. Always remember that fminsearch 
% minimizes, so you need to put a negative sign to the output of the
% fminsearh. 

X0 =  ;

options =  optimset('TolFun',1e-12,...
    'MaxFunEvals',1e10,...
    'MaxIter',1e10,...
    'TolX',1e-12,...
    'Display','iter');

objfunc =@(x) loglikelihood(x,X,y);
[theta_sim,fval,exitFlag,output] = fminsearch(objfunc,X0,options);
% 
fprintf('The number of iterations was : %d\n', output.iterations);
fprintf('The best function value found was : %g\n', fval);

 
%% Exercice #2 %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear
clc

% In the following exercice we will estimate a multinomial logit. We start
% by generating 3 normally distributed variables. You can use randn() command
% to generate them. Make sure to avoid having a mean of zero for the random
% variables. A line should correpond to a choice occasion, while each
% column is considered to be the same characteristic attributed to a 
% different alternative. Thus, there are 3 alternatives and N choice occasions 
% Then, you need to generate three parameters. The values
% it shoud take = 1, -1 and 0.5. We will aim to back out these
% coefficients. 

N =  
X =  
theta =  

% Next, generate 3 random variables from extreme value distribution using
% the command evrnd()

epsi = 

% Create three columns combining the observed part, X*theta, with the 
% unobserved epsi for each of the three alternatives. 

u =  ;

%% Next, we will find the multinomial outcomes. The intuition of a logit 
% consists on choosing the alternative that provides the largest benefit.
% That is, if there are three alternatives, then if an individual picks
% alternative #1 is because the sum of observed and unobserved parts derived
% by alternative #1 are higher than those from the other two alternatives.

y = zeros(N,1);

for i = 1:N
    if 
        y(i) =  
    elseif  
        y(i) =  
    elseif  
        y(i) =  
    end
end

% Count the number of times each alternative is selected and store it into
% n1, n2 and n3. 

n1 = sum(y==1);
n2 = sum(y==2);
n3 = sum(y==3);
n4 = sum(y==0);

%% Next, we will create an Simulated Maximum likehood estimator of theta 
% To do so, follow the next steps: 
% First, generate 3 vectors d1, d2 and d3 each equally dividing the space. 
% The will capture possible values for parameters theta1, theta2 and theta3 
% assuming that θ1 ∈ [-2, 2]; 
% θ2 ∈ [-2, 2] and θ3 ∈ [-2, 2]; 

e1 =  ; 
e2 =  ; 
e3 =  ;

% We will generate 100 simulated probabilities. Define ns as the number of
% simluations, and create ns sets of Nx3 extreme value random values
ns = 100;
epsi_sim =  ;

%%
% Next, for each combination of (θ1, θ2, θ3) simulate the probability
% of selecting each alternative. Average over the simulations to
% get a precise estimation of each probability at (θ1, θ2, θ3). Then,
% evaluate the loglikelihood at (θ1, θ2, 0.5) using the average probabilities
% and store it. Repeat for all combinations of (θ1, θ2, θ3).  

% Create a loop over each combination of (θ1, θ2, θ3) points
n_t1= ; 
n_t2= ;
n_t3= ;

% create a 
x1 =  ;
x2 =  ;
x3 =  ;

for i = 1:n_t1 
    for j = 1:n_t2 
        for h = 1:n_t3

            %For each combination of (θ1, θ2, θ3) simulate ns
            %probabilities 
            for sim = 1:ns
      
            end 
            
            % Then, average over simulated probabilities
 
            
            % Compute the ll at the (θ1, θ2, θ3) and store it

             clear s1 s2 s3
        end

    end
    
end

% Once all the values of the loglikehood are stored, select from the matrix
% the one that maximizes the loglikehood. 

% max of the max of the rows
 
%% Next we provide a graphical representation of the simulated log-likelihood 
% To do it, you will need to use a combination of commands meshgrid, mesh,
% and surf. 

[th1,th2]=meshgrid(e1,e2);

subplot(1,1,1); mesh(th1,th2,llfirst(:,:,11)); 

surf(th1,th2,llfirst(:,:,15));
title('SLL Function: 100 simulations'); xlabel('theta1'); ylabel('theta2'); 
zlabel('simulated log-likelihood'); grid;
hold on

% Please discuss what would happen it we modified the number of simulations
% upward or downward. 


%% Finally, find the estimates using an automatic procedure. Please use 
% fminseach as algorithm. 

%%%%%%%%%%%% This minimizes a discrete function %%%%%%%%%
options =  optimset('TolFun',1e-12,...
    'MaxFunEvals',1e10,...
    'MaxIter',1e10,...
    'TolX',1e-12,...
    'Display','off') ;
for s = 1:10 
    x0 =  ;
    objfunc =@(x) sml_logit(x,n1,n2,n3,X,epsi_sim);
    [theta_sim,fval,exitFlag,output] = fminsearch(objfunc,x0,options);
    fprintf('The number of iterations was : %d\n', output.iterations);
    fprintf('The best function value found was : %g\n', fval);
    theta_store(s,:) = theta_sim;
    fval_store(s,:) = fval;
end
