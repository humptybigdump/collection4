%% Nonlinear Kalman Filter Step for Polynomial Measurement Models – Multiple Methods 

% Dependencies
% [flist,plist] = matlab.codetools.requiredFilesAndProducts('NonlinearKalman.m'); [flist'; {plist.Name}'] 
% ./lib/*, nonlinearestimation, Statistics and Machine Learning Toolbox
addpath('./lib')
addpath(genpath('./lib/nonlinearestimation'))
addpath('../../../../../../Matlab-lib/export_fig')

clear



%% User Definitions (Change Parameter Values Here) 

% Decide which filter should be plotted in the visual filtering window
plot_mode = 'UKF'; % Analytical, EKF, UKF, GT



% System Model Parameters
mode = 'cubic_EKF'; % cubic_UKF, cubic_EKF, quadratic, linear

switch mode
  case 'cubic_UKF'
    % UKF performs best here
    % Polynomial (nonlinear) sensor characteristic h(x)
    % h(x) = p₃·x³ + p₂·x² + p₁·x + p₀  +  v
    meas_poly = [1 0 0 0]*.03; % [p3 p2 p1 p0]
    % Prior density  𝒩(x-μₚ,σₚ²)
    prior_mean = 0; % mean μₚ
    prior_std  = 2; % standard deviation σₚ
    meas_value = 1; % ŷ
    meas_std   = .5; 

  case 'cubic_EKF'
    % EKF performs best here, UKF bad 
    % Polynomial (nonlinear) sensor characteristic h(x)
    % h(x) = p₃·x³ + p₂·x² + p₁·x + p₀  +  v
    meas_poly = [1 0 0 0]*.05; % [p3 p2 p1 p0]
    % Prior density  𝒩(x-μₚ,σₚ²)
    prior_mean = -2; % mean μₚ
    prior_std  = 2; % standard deviation σₚ
    % Measurement  ŷ
    meas_value = 1.5; % ŷ
    meas_std   = 1; 

  case 'quadratic'
    % Polynomial (nonlinear) sensor characteristic h(x)
    % h(x) = p₃·x³ + p₂·x² + p₁·x + p₀  +  v
    meas_poly = [.2 0 0]; % [p3 p2 p1 p0]
    % Prior density  𝒩(x-μₚ,σₚ²)
    prior_mean = -1; % mean μₚ
    prior_std  = 2; % standard deviation σₚ
    % Measurement  ŷ
    meas_value = 3; % ŷ
    meas_std   = 1; 


  case 'linear' 
    % As expected, all filters give the same result for a linear system. 
    % Linear sensor characteristic h(x)
    % h(x) = p₁·x + p₀  +  v
    meas_poly = [1 0]; % [p1 p0]
    % Prior density  𝒩(x-μₚ,σₚ²)
    prior_mean =  -1; % mean μₚ
    prior_std  =  2; % standard deviation σₚ
    % Measurement  ŷ
    meas_value = 2; % ŷ
    meas_std   = 1; 
end




%% Initializations

% Polynomial (nonlinear) sensor characteristic h(x) 
% h(x) = p₃·x³ + p₂·x² + p₁·x + p₀  +  v
meas_fun  = @(x) polyval(meas_poly,x); % h(x) function_handle 

% Results collection
results = struct();

% Gaussian probability density function (PDF) : 𝒩(x-μₚ,σₚ²) 
gausspdf1D = @(x, mean, var) 1/(sqrt(2*pi*var)) * exp(-.5 * ((x-mean)).^2/var); % function_handle  

% PDF of prior : 𝒩(x-μₚ,σₚ²) 
prior_pdf = @(x) gausspdf1D(x, prior_mean, prior_std^2); % function_handle  
 


%% Calculations 1: Analytical Moments

% [SI20/21 Lecture6 p9..13 ES-MOMGS1..5]
% Gaussian moments, vectorized implementation
% C = gauss_centralmoment(n,stdG) 
% E = gauss_moment(n, muG, stdG)  

% [SI20/21 Lecture5 p21 NLS-PFFLT1; SI20/21 Lecture6 p7 NLKF-AMOMBSP1] 
% E{ h(x) } = ĥₚ = p₃·E₃ + p₂·E₂ + p₁·E₁ + p₀ = meas_expect
meas_poly_order = flip(0:numel(meas_poly)-1); % [3 2 1 0] 
meas_expect = sum( meas_poly .* gauss_moment(meas_poly_order, prior_mean, prior_std) ); % (1 x 1) 

% [SI20/21 Lecture5 p21..22 NLS-PFFLT1..2; SI20/21 Lecture6 p8 NLKF-AMOMBSP2]
% E{ (x-μₚ)·(h(x)-ĥₚ) } = E{ x·h(x) } - μₚ·ĥₚ = Cxy 
% E{ x·h(x) } = p₃·E₄ + p₂·E₃ + p₁·E₂ + p₀·E₁ = meas_x_expect
meas_x_expect = sum( meas_poly .* gauss_moment(meas_poly_order+1, prior_mean, prior_std) ); % (1 x 1) 
Cxy = meas_x_expect - prior_mean*meas_expect;

% [SI20/21 Lecture5 p21..22 NLS-PFFLT1..2; SI20/21 Lecture6 p8 NLKF-AMOMBSP2]
% E{ (h(x)-ĥₚ)² } = E{ h²(x) } - ĥₚ²             = Cyy 
% E{ h²(x) } = E{ (p₃·x³ + p₂·x² + p₁·x + p₀)² } = meas_sqr_expect
% Polynomial multiplication is convolution of coefficients
meas_poly_sqr = conv(meas_poly, meas_poly); 
meas_poly_sqr_order = flip(0:numel(meas_poly_sqr)-1); % [6 5 4 3 2 1 0] vector representing the exponent for the polynomial vector meas_poly_sqr    
meas_sqr_expect = sum( meas_poly_sqr .* gauss_moment(meas_poly_sqr_order, prior_mean, prior_std) ); % (1 x 1) 
Cyy = meas_sqr_expect - meas_expect^2 + meas_std^2; % (1 x 1)  % Note that the addition of meas_std², which is Cv, was not explicitly shown in the lecture 

% σₚ² = Cxx
Cxx = prior_std^2;            % (1 x 1)

% Cov_z matrix
z_Cov = [Cxx Cxy; Cxy Cyy];   % (2 x 2) 


% [SI20/21 Lecture5 p22 NLS-PFFLT2; SI20/21 Lecture6 p8 NLKF-AMOMBSP2]
% Probabilistic Filter Step
% μₑ  = μₚ  + Cxy/Cyy*(ŷ-ĥₚ) = posterior_mean
% σₑ² = σₚ² - Cxy²/Cyy       = posterior_var
posterior_mean = prior_mean  + Cxy/Cyy*(meas_value-meas_expect);
posterior_var  = prior_std^2 - Cxy^2/Cyy;
posterior_std  = sqrt(posterior_var);

% Save results
results.Analytical.posterior_mean = posterior_mean;
results.Analytical.posterior_std  = posterior_std; 
results.Analytical.z_mean         = [prior_mean; meas_expect];
results.Analytical.z_cov          = z_Cov;



%% Calculations 2 : Extended Kalman Filter (EKF)

% Linearization of measurement equation 
%      h(x) =   p₃·x³ +   p₂·x² + p₁·x + p₀
% ∂/∂x h(x) = 3·p₃·x² + 2·p₂·x  + p₁
meas_deriv_poly = polyder(meas_poly); % [q2 q1 q0] 

% [SI20/21 Lecture5 p11 NLS-LINMESS]  
% H = ∂/∂x h(x)|x=μₚ = meas_linear   
meas_slope = polyval(meas_deriv_poly, prior_mean);

% [SI20/21 Lecture5 p12 NLS-LINEKF]
% Filter Step   
% K  = CₚH(Cᵥ+HCₚHᵀ)⁻¹  = kalman_gain
% μₑ = μₚ + K·(ŷ-h(μₚ)) = posterior_mean
% Cₑ = Cₚ - KHᵀCₚ       = posterior_var
kalman_gain    = prior_std^2 * meas_slope / ( meas_std^2 + meas_slope^2*prior_std^2 );
innovation     = meas_value - meas_fun(prior_mean);
posterior_mean = prior_mean + kalman_gain * innovation; % Note: in [SI20/21 Lecture5 p12 NLS-LINEKF] it says/said incorrectly minus instead of plus    
posterior_var  = prior_std^2 - kalman_gain * meas_slope * prior_std^2;
posterior_std  = sqrt(posterior_var);

% [SI20/21 Lecture5 p20 NLS-ALTKF]
% Cov_z  (only for completeness & plot, not necessary for EKF method) 
Cxx = prior_std^2;                           % (1 x 1)
Cyy = prior_std^2*meas_slope^2 + meas_std^2; % (1 x 1) 
Cxy = meas_slope * prior_std^2;              % (1 x 1)
z_Cov = [Cxx Cxy; Cxy Cyy];                  % (2 x 2) 

% Save results
results.EKF.posterior_mean = posterior_mean;  % (1 x 1)
results.EKF.posterior_std  = posterior_std;   % (1 x 1)
results.EKF.z_mean         = [prior_mean; meas_fun(prior_mean)]; % (2 x 1)
results.EKF.z_cov          = z_Cov;                              % (2 x 2)
% EKF-specific: tangent of measurement function 
results.EKF.meas_tangent   = [prior_mean, meas_fun(prior_mean), meas_slope]; % (1 x 3) : x, y, m 

% Alternatively: use the ISAS "Nonlinear Estimation Toolbox", https://nonlinearestimation.bitbucket.io/ 
% https://nonlinearestimation.bitbucket.io/getting-started-nonlinear-problem-linear-filter.html
measModel = AdditiveNoisePolynomialMeasurementModel(meas_poly);
measModel.setNoise(Gaussian(0, meas_std^2));
filter = EKF();
filter.setState(Gaussian(prior_mean, prior_std^2));
% Implementation somewhat difficult to find due to code structure, it's here: Utils.kalmanUpdate()  
filter.update(measModel, meas_value);
% Verify if toolbox-EKF gives the same results as our plain implementation from the lecture here  
[toolbox_mean, toolbox_cov] = filter.getStateMeanAndCov();
assert( abs(toolbox_mean-posterior_mean)<=1e-9 )
assert( abs(toolbox_cov -posterior_var )<=1e-9 )



%% Calculations 3 : Unscented Kalman Filter (UKF)

% Select one of 2 ways of drawing UKF samples
% 'cartesian' : as in lecture
% 'rhombus'   : as in toolbox (test against toolbox is performed)  
sample_method = 'cartesian'; % cartesian, rhombus 

switch sample_method
  case 'cartesian'
    % [SI20/21 Lecture6 p24 NLKF-UKF] 
    % UKF sampling, standard normal distribution (lecture version) 
    snv_prior = [-1 -1  1  1];           % (1 x 4)
    snv_noise = [-1  1 -1  1];           % (1 x 4)
  case 'rhombus'
    % UKF sampling, standard normal distribution (toolbox version)
    snv_prior = [-1  0  0  1]*sqrt(2);   % (1 x 4)
    snv_noise = [ 0 -1  1  0]*sqrt(2);   % (1 x 4)
  otherwise
    error('Wrong switch')
end
% cov([snv_prior;snv_noise]',1) % check covariance of the deterministic samples, should be eye(2) matrix   

% Transformation from standard normal to wanted Gaussian density 
prior_samples = snv_prior*prior_std + prior_mean;   % (1 x 4) 
noise_samples = snv_noise*meas_std + 0;             % (1 x 4) mean-free noise 

% Propagate state samples through measurement function & include additive noise  
meas_samples  = meas_fun(prior_samples);            % (1 x 4) 
meas_samples_noisy = meas_samples + noise_samples;  % (1 x 4)  

% Combine measurement & state samples to joint 2D vector z = [x y]ᵀ
joint_samples = [prior_samples; meas_samples_noisy];      % (2 x 4)

% Calculate moments from samples
z_mean = mean(joint_samples,2); % (2 x 1) 
z_Cov  = cov(joint_samples',1); % (2 x 2) % use "naive" weighting as in the toolbox : SampleBasedLinearGaussianFilter.getMeasModelMomements()  
Cxx = z_Cov(1,1);
Cxy = z_Cov(1,2);
Cyy = z_Cov(2,2);

% [SI20/21 Lecture5 p19 NLS-KDGVT] 
% Probabilistic Filter Step
% μₑ  = μₚ  + Cxy/Cyy*(ŷ-ĥₚ) = posterior_mean
% σₑ² = σₚ² - Cxy²/Cyy       = posterior_var
%innovation     = meas_value  - meas_fun(prior_mean); % Attention, use the sample-mean as more reliable estimate here, instead!  
innovation     = meas_value  - z_mean(2); 
posterior_mean = prior_mean  + Cxy/Cyy * innovation;
posterior_var  = prior_std^2 - Cxy^2/Cyy;   
%posterior_var  = Cxx - Cxy^2/Cyy;
posterior_std  = sqrt(posterior_var);

% Save results
results.UKF.posterior_mean = posterior_mean;
results.UKF.posterior_std  = posterior_std; 
results.UKF.z_mean         = z_mean;
results.UKF.z_cov          = z_Cov;
% UKF-specific: samples from joint space z=[x y]ᵀ
results.UKF.joint_samples = joint_samples;

% Alternatively: use the ISAS "Nonlinear Estimation Toolbox", https://nonlinearestimation.bitbucket.io/ 
% https://nonlinearestimation.bitbucket.io/getting-started-nonlinear-problem-linear-filter.html
% measModel = AdditiveNoisePolynomialMeasurementModel(meas_poly); % reduced sampling, optimized for additive noise system (not in lecture)  
measModel = NaivePolynomialMeasurementModel(meas_poly); % Cartesian sampling as in [SI2021 Lecture6 p24 NLKF-UKF] 
measModel.setNoise(Gaussian(0, meas_std^2));
filter = UKF();
filter.setSampleScalings(0,0); % don't use the sample at the origin (like in the lecture)  
filter.setState(Gaussian(prior_mean, prior_std^2));
% Implementation somewhat difficult to find due to code structure, it's here: 
%  - "main" update method              : IterativeKalmanFilter.updateNonlinear()  
%  - Standard Normal Sampling          : GaussianSamplingUKF.getStdNormalSamples() 
%  - Cholesky sample transformation 
%    & propagation through meas model  : SampleBasedLinearGaussianFilter.evaluateMeasModelUncorr()  
%  - Moment calculation from samples   : SampleBasedLinearGaussianFilter.getMeasModelMomements() 
%  - Kalman filter step                : Utils.kalmanUpdate()  
filter.update(measModel, meas_value);
if strcmp(sample_method,'rhombus') % slightly different result for cartesian samples as in lecture  
  % Verify if toolbox-EKF gives the same results as our plain implementation from the lecture here  
  [toolbox_mean, toolbox_cov] = filter.getStateMeanAndCov();
  assert( abs(toolbox_mean-posterior_mean)<=1e-9 )
  assert( abs(toolbox_cov -posterior_var )<=1e-9 )
end



%% Calculations 4 : Ground Truth (GT) 

% Likelihood : f(ŷ|x) = fᵥ(ŷ-h(x))
% Measurement noise density fᵥ(v) is Gaussian with zero mean and meas_std^2 variance  
likelihood = @(x) gausspdf1D(meas_value, meas_fun(x), meas_std^2); % function_handle  

% Joint density in z=[x y]ᵀ : f(x,y) = f(y|x)·fₚ(x)
joint_dens = @(x,y) gausspdf1D(y, meas_fun(x), meas_std^2) .* prior_pdf(x); % function_handle 

% Density of measurement as expected from prior and measurement function
% f(y) = ∫ f(x,y) dx   (use numerical integration) 
meas_dens = @(y) integral(@(x) joint_dens(x,y(1)), -inf, inf);

% Posterior: f(x|ŷ) = f(x,ŷ)÷f(y) = f(ŷ|x)·fₚ(x)÷f(y)
posterior_pdf = @(x) likelihood(x) .* prior_pdf(x) / meas_dens(meas_value);

% Moments (for Best Gaussian approximation)
posterior_mean = integral(@(x) x   .*posterior_pdf(x), -inf, inf);
posterior_corr = integral(@(x) x.^2.*posterior_pdf(x), -inf, inf);
posterior_var  = posterior_corr - posterior_mean^2;
posterior_std  = sqrt(posterior_var);

% Save results
results.GT.likelihood     = likelihood;
results.GT.joint_dens     = joint_dens; 
results.GT.meas_dens      = meas_dens;
results.GT.posterior_pdf  = posterior_pdf;
results.GT.posterior_mean = posterior_mean;
results.GT.posterior_std  = posterior_std; 



%% Plot : Filtering Visualization

% Initialize figure 
name = 'NonlinearKalmanVisualize'; 
%fig = figure(); % use new figure every time 
fig = figure(582343); % use same figure when evaluated repeatedly (change number randomly) 
clf(fig); % if same fig window is reused: clear it  
set(fig, 'NumberTitle','off', 'Name',name, 'Color','white') % title bar; transparent  
% Make quadratic
fig.Position(3) = fig.Position(3)+diff(fig.InnerPosition(3:4));

% Limits
LimitsX = [-5 5];
LimitsY = [-5 5];

% Axes for Nonlinear Function
axF = axes(fig); % create axes handle  
set(axF, 'Color','none', 'TickLabelInterpreter','LaTeX') % transparent ax; latex 
axF.NextPlot = 'add'; % hold on 
set([axF.XLabel,axF.YLabel,axF.ZLabel], 'Interpreter','LaTeX') % latex 
set(axF, 'XGrid','on', 'YGrid','on', 'ZGrid','on', 'XMinorGrid','off', 'YMinorGrid','off', 'ZMinorGrid','on')  
set(axF, 'MinorGridLineStyle','-', 'GridColor','black', 'MinorGridColor','black') 
set(axF, 'GridAlpha',.15, 'MinorGridAlpha',.05) 
set([axF.XAxis,axF.YAxis,axF.ZAxis], 'Color','black') % axes black instead of grey: looks sharp when printing 
%axis(axF, 'equal') % keep equal proportions along all axes 
axF.YAxisLocation = 'right';
axF.XAxisLocation = 'top';
axF.XAxis.Visible = 'on';
%axF.YAxis.Label.String = '$y$';
%axF.XAxis.Label.String = '$x$';
axF.DataAspectRatio = [1 1 1];
axF.XAxis.Limits = LimitsX;
axF.YAxis.Limits = LimitsY;
axF.XAxis.TickValues = -5:5;
axF.YAxis.TickValues = -5:5;
axF.XAxis.TickLabels = [];
axF.YAxis.TickLabels = [];


% Axes for Prior & Posterior State
axX = axes(fig); % create axes handle  
set(axX, 'Color','none', 'TickLabelInterpreter','LaTeX') % transparent ax; latex 
axX.NextPlot = 'add'; % hold on 
set([axX.XLabel,axX.YLabel,axX.ZLabel], 'Interpreter','LaTeX') % latex 
set(axX, 'XGrid','on', 'YGrid','of', 'ZGrid','on', 'XMinorGrid','on', 'YMinorGrid','of', 'ZMinorGrid','on')  
set(axX, 'MinorGridLineStyle','-', 'GridColor','black', 'MinorGridColor','black') 
set(axX, 'GridAlpha',.15, 'MinorGridAlpha',.05) 
set([axX.XAxis,axX.YAxis,axX.ZAxis], 'Color','black') % axes black instead of grey: looks sharp when printing 
%axX.XAxis.Visible = 'off';
axX.YAxisLocation = 'left'; % left, right
axX.XAxis.Label.String = '$x$';
axX.YAxis.Label.String = '$f(x)$'; % $f(x)$, $f^{\mathrm{p}}(x)$ 
axX.YAxis.Direction = 'reverse'; % normal, reverse 
axX.XAxis.Limits = LimitsX;
%axX.YAxis.Label.HorizontalAlignment = 'right';
axX.YAxis.TickValues = [];
axX.XAxis.TickValues = -5:5;

% Axes for Measurement
axY = axes(fig); % create axes handle  
set(axY, 'Color','none', 'TickLabelInterpreter','LaTeX') % transparent ax; latex 
axY.NextPlot = 'add'; % hold on 
set([axY.XLabel,axY.YLabel,axY.ZLabel], 'Interpreter','LaTeX') % latex 
set(axY, 'XGrid','on', 'YGrid','on', 'ZGrid','on', 'XMinorGrid','on', 'YMinorGrid','on', 'ZMinorGrid','on')  
set(axY, 'MinorGridLineStyle','-', 'GridColor','black', 'MinorGridColor','black') 
set(axY, 'GridAlpha',.15, 'MinorGridAlpha',.05) 
set([axY.XAxis,axY.YAxis,axY.ZAxis], 'Color','black') % axes black instead of grey: looks sharp when printing 
axY.XAxisLocation = 'bottom'; % bottom, top
axY.XAxis.Label.String = '$y$';
axY.YAxis.Label.String = '$f(y)$';
axY.YAxis.Direction = 'reverse'; % normal, reverse 
axY.XAxis.Limits = LimitsY; 
view(axY, [90 -90])
%axY.YAxis.Label.HorizontalAlignment = 'right';
axY.YAxis.TickValues = [];
%axY.DataAspectRatio = [1 1 1];
axY.XAxis.TickValues = -5:5;

% Layout
left = 0.09;
bottom = left;
mid_lr = 0.32;
mid_tb = mid_lr;
width  = 0.57;
height = width;
d = .01;
axF.Position = [mid_lr    mid_tb    width            height];
axX.Position = [mid_lr    bottom    width            mid_tb-bottom-d];
axY.Position = [left      mid_tb    mid_lr-left-d    height];

% Colors
cOrd = axF.ColorOrder;
col = struct();
col.prior = cOrd(1,:); % prior density (pdf, mean, std)
col.func  = cOrd(5,:); % measurement function 
col.joint = cOrd(3,:); % joint Ellipse
col.meas1 = cOrd(6,:); % predicted / expected measurement
col.meas2 = cOrd(7,:); % actual measurement
col.post  = cOrd(2,:); % posterior
col.apprx = cOrd(4,:); % samples (UKF), or tangent (EKF)

% Line appearance
lw = 1;       % Common line width 
ls_std = '-'; % Line style for standard deviation
lw_std = .1;  % Line width for standard deviation

% Prior density 
% PDF of prior : 𝒩(x-μₚ,σₚ²) 
hp_prior = fplot(axX, prior_pdf, 'LineWidth',lw);
% Mean & Std of prior state density : μₚ, μₚ+σₚ, μₚ-σₚ  
hm_prior  = plot(axX, repmat(prior_mean,2,1), [0;1/sqrt(2*pi)/prior_std], 'LineWidth',lw);
hs1_prior = plot(axX, repmat(prior_mean-prior_std,2,1), [0;exp(-.5)/sqrt(2*pi)/prior_std], 'LineStyle',ls_std, 'LineWidth',lw_std);
hs2_prior = plot(axX, repmat(prior_mean+prior_std,2,1), [0;exp(-.5)/sqrt(2*pi)/prior_std], 'LineStyle',ls_std, 'LineWidth',lw_std);
set([hp_prior,hm_prior,hs1_prior,hs2_prior], 'Color',col.prior)

% Measurement
hp_meas  = plot(axY, [1,1]*meas_value, [0,20]);
hp_measF = plot(axF, axF.XAxis.Limits, [1,1]*meas_value);
set([hp_meas,hp_measF], 'Color',col.meas2, 'LineStyle','-.', 'LineWidth',lw)


% % Decide what should be plotted in the visual filtering window (use this either here OR at the beginning of the script) 
% plot_mode = 'EKF'; % Analytical, EKF, UKF, GT


res = results.(plot_mode);

fig.Name = sprintf('NonlinearKalman: %s',plot_mode);

if strcmpi(plot_mode, 'GT')  % === Ground Truth === 
 
  % Posterior PDF
  gt_posterior = fplot(axX, res.posterior_pdf, 'Color',col.post, 'LineWidth',lw);
  
  % Measurement density
  % integral(@(y) arrayfun(res.meas_dens,y), -inf, inf) % Check normalization 
  gt_meas = fplot(axY, @(y) arrayfun(res.meas_dens,y), 'Color',col.meas1, 'LineWidth',lw);  % This takes a few seconds... 
  % gt_meas.MeshDensity = 100; % Increase resolution
  axY.YAxis.Limits(2) = max(gt_meas.YData);
  
  % Measurement function
  hp_measfun = fplot(axF, meas_fun, 'Color',col.func, 'LineWidth',lw*3);
  
  % Joint density 
  gt_joint = fcontour(axF, res.joint_dens);
  gt_joint.LevelList = 1/(2*pi*prior_std*meas_std) * exp( -.5 * (1:15) );
  gt_joint.LineColor = col.joint;
  
else                         % === Analytical, EKF, UKF === 
  
  % Joint samples (UKF)
  if isfield(res, 'joint_samples')
    hs_samples = scatter(axF, res.joint_samples(1,:), res.joint_samples(2,:), 'MarkerEdgeColor',col.apprx);
    hs_samples.Marker = '.';
    hs_samples.SizeData = 270;
  end
  % PDF of posterior state density : 𝒩(x-μₑ,σₑ²)
  posterior_pdf  = @(x) gausspdf1D(x, res.posterior_mean, res.posterior_std^2); % function_handle
  hp_posterior   = fplot(axX, posterior_pdf, 'LineWidth',lw);
  % Mean & Std of posterior state density : μₑ, μₑ+σₑ, μₑ-σₑ
  hm_posterior   = plot(axX, repmat(res.posterior_mean,2,1), [0;1/sqrt(2*pi)/res.posterior_std], 'LineWidth',lw);
  hs1_posterior  = plot(axX, repmat(res.posterior_mean-res.posterior_std,2,1), [0;exp(-.5)/sqrt(2*pi)/res.posterior_std], 'LineStyle',ls_std, 'LineWidth',lw_std);
  hs2_posterior  = plot(axX, repmat(res.posterior_mean+res.posterior_std,2,1), [0;exp(-.5)/sqrt(2*pi)/res.posterior_std], 'LineStyle',ls_std, 'LineWidth',lw_std);
  hs1_posteriorF = plot(axF, repmat(res.posterior_mean-res.posterior_std,2,1), axF.YAxis.Limits, 'LineStyle','-.', 'LineWidth',lw);
  hs2_posteriorF = plot(axF, repmat(res.posterior_mean+res.posterior_std,2,1), axF.YAxis.Limits, 'LineStyle','-.', 'LineWidth',lw);
  hm_posteriorF  = plot(axF, repmat(res.posterior_mean,2,1), axF.YAxis.Limits, 'LineWidth',lw);
  set([hp_posterior,hm_posterior,hs1_posterior,hs2_posterior,hs1_posteriorF,hs2_posteriorF,hm_posteriorF], 'Color',col.post)
  
  % Tangent of measurement function (EKF)
  if isfield(res, 'meas_tangent')
    x0 = res.meas_tangent(1); % reference point x coordinate
    y0 = res.meas_tangent(2); % reference point y coordinate
    m  = res.meas_tangent(3); % slope of tangent
    hp_tangent = fplot(axF, @(x) (x-x0)*m + y0, 'Color',col.apprx, 'LineWidth',lw);
  end
  
  
  % PDF of measurement (as expected from prior & measurement equation)
  meas_pdf = @(y) gausspdf1D(y, res.z_mean(2), res.z_cov(2,2)); % function_handle
  hp_meas = fplot(axY, meas_pdf, 'LineWidth',lw);
  % Mean & Std
  hm_meas  = plot(axY, repmat(res.z_mean(2),2,1), [0;1/sqrt(2*pi*res.z_cov(2,2))], 'LineWidth',lw);
  hs1_meas = plot(axY, repmat(res.z_mean(2)-sqrt(res.z_cov(2,2)),2,1), [0;exp(-.5)/sqrt(2*pi*res.z_cov(2,2))], 'LineStyle',ls_std, 'LineWidth',lw_std);
  hs2_meas = plot(axY, repmat(res.z_mean(2)+sqrt(res.z_cov(2,2)),2,1), [0;exp(-.5)/sqrt(2*pi*res.z_cov(2,2))], 'LineStyle',ls_std, 'LineWidth',lw_std);
  set([hp_meas,hm_meas,hs1_meas,hs2_meas], 'Color',col.meas1)
  axY.YAxis.Limits = [0 max(hp_meas.YData)];
  
  % Projection of mean & standard deviation
  hm_projX  = plot(axF, [res.z_mean(1);res.z_mean(1)], [axF.YLim(1),res.z_mean(2)], 'Color',col.prior, 'LineWidth',lw);
  hm_projY  = plot(axF, [res.z_mean(1);axF.XLim(1)], [res.z_mean(2),res.z_mean(2)], 'Color',col.meas1, 'LineWidth',lw);
  hs1_projX = plot(axF, [res.z_mean(1)-sqrt(res.z_cov(1,1));res.z_mean(1)-sqrt(res.z_cov(1,1))], [axF.YLim(1),res.z_mean(2)-sqrt(res.z_cov(2,2))], 'LineStyle',ls_std, 'Color',col.prior, 'LineWidth',lw_std);
  hs1_projY = plot(axF, [res.z_mean(1)-sqrt(res.z_cov(1,1));axF.XLim(1)], [res.z_mean(2)-sqrt(res.z_cov(2,2)),res.z_mean(2)-sqrt(res.z_cov(2,2))], 'LineStyle',ls_std, 'Color',col.meas1, 'LineWidth',lw_std);
  hs2_projX = plot(axF, [res.z_mean(1)+sqrt(res.z_cov(1,1));res.z_mean(1)+sqrt(res.z_cov(1,1))], [axF.YLim(1),res.z_mean(2)+sqrt(res.z_cov(2,2))], 'LineStyle',ls_std, 'Color',col.prior, 'LineWidth',lw_std);
  hs2_projY = plot(axF, [res.z_mean(1)+sqrt(res.z_cov(1,1));axF.XLim(1)], [res.z_mean(2)+sqrt(res.z_cov(2,2)),res.z_mean(2)+sqrt(res.z_cov(2,2))], 'LineStyle',ls_std, 'Color',col.meas1, 'LineWidth',lw_std);
  
  % Measurement function
  hp_measfun = fplot(axF, meas_fun, 'Color',col.func, 'LineWidth',lw*3);
  
  % Joint Gaussian ellipse z
  % f = @(x,y) ([x;y]-res.z_mean)'*(res.z_cov\([x;y]-res.z_mean)) - 1; % non-vectorized quadratic form (exponent of Gaussian set to std)
  f = @(x,y) reshape( dot(([x(:)';y(:)']-res.z_mean),  (res.z_cov\([x(:)';y(:)']-res.z_mean)), 1), size(x)); % vectorized quadratic form, faster
  
  % % Single contour line (1 sigma)
  % hz_ellp = fimplicit(axF, @(x,y) f(x,y)-1);
  
  % Multiple contour lines (1 sigma, 2 sigmas, 3 sigmas, etc.)
  hz_ellp = fcontour(axF, f, 'LevelList',1:15); %
  hz_ellp.MeshDensity = 200;
  hz_ellp.LineColor = col.joint;
  
end

axF.Children = flip(axF.Children); % flip view order
axY.Children = flip(axY.Children);

% Save figure
meas_poly_str = strjoin(arrayfun(@num2str,meas_poly,'UniformOutput',false),",");
fname = sprintf('figures/NonlinearKalman_mode=%s_measPoly=%s_prMean=%g_prStd=%g_measVal=%g_measStd=%g_plot=%s', mode, meas_poly_str, prior_mean, prior_std, meas_value, meas_std, plot_mode);
export_fig(fig, fname, '-pdf');




%% Plot : Compare Filter Results
drawnow

% Initialize figure 
name = 'NonlinearKalmanCompare'; 
%fig = figure(); % use new figure every time 
fig2 = figure(8529843); % use same figure when evaluated repeatedly (change number randomly) 
clf(fig2); % if same fig window is reused: clear it  
set(fig2, 'NumberTitle','off', 'Name',name, 'Color','white') % title bar; transparent  

ax = axes(fig2); % create axes handle  
set(ax, 'Color','none', 'TickLabelInterpreter','LaTeX') % transparent ax; latex 
ax.NextPlot = 'add'; % hold on 
set([ax.XLabel,ax.YLabel,ax.ZLabel], 'Interpreter','LaTeX') % latex 
set(ax, 'XGrid','on', 'YGrid','on', 'ZGrid','on', 'XMinorGrid','on', 'YMinorGrid','on', 'ZMinorGrid','on')  
set(ax, 'MinorGridLineStyle','-', 'GridColor','black', 'MinorGridColor','black') 
set(ax, 'GridAlpha',.15, 'MinorGridAlpha',.05) 
set([ax.XAxis,ax.YAxis,ax.ZAxis], 'Color','black') % axes black instead of grey: looks sharp when printing 

% Plot the Posteriors
% Estimated posteriors
types = {'EKF', 'UKF', 'Analytical', 'GT'};
hpost_est = matlab.graphics.function.FunctionLine.empty();
for k = 1:length(types)
  type = types{k};
  res = results.(type);
  posterior_pdf  = @(x) gausspdf1D(x, res.posterior_mean, res.posterior_std^2); % function_handle
  hpost_est(end+1) = fplot(ax, posterior_pdf, 'DisplayName',type);
end
set(hpost_est(end), 'DisplayName','GT-Gauss', 'LineStyle',':', 'Color','black')

% Ground truth posterior
hpost_gt  = fplot(ax, results.GT.posterior_pdf, 'DisplayName','GT', 'Color','black', 'LineStyle','-', 'LineWidth',1);
set(hpost_est, 'LineWidth',2)

ax.Children = flip(ax.Children);
ax.XAxis.Label.String = 'x';
ax.YAxis.Label.String = '$f(x)$';
ax.XAxis.TickValues = -5:5;
%ax.YLim = [0 mx];

% Legend
lg = legend(ax, [hpost_est,hpost_gt]);
lg.Location = 'best';

% Save figure
meas_poly_str = strjoin(arrayfun(@num2str,meas_poly,'UniformOutput',false),",");
fname = sprintf('figures/NonlinearKalman_mode=%s_measPoly=%s_prMean=%g_prStd=%g_measVal=%g_measStd=%g_plot=%s', mode, meas_poly_str, prior_mean, prior_std, meas_value, meas_std, 'ALL');
export_fig(fig2, fname, '-pdf');





