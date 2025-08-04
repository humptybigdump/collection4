% function to calculate psi as function of theta

% set van Genuchten parameters 
% Define soil hydraulic functions
%-----------------------------------------------------------------------
%   soil typ after  Carsel & Parrish (1988)
%   Van-Genuchten(1980)-Mualem(1976)-Parametrization
%
%     Typ  Silt Sand clay   thr     ths   alpha    n       ks
%                          [-]     [-]   [1/cm]  [-]    [cm/h]
%
%   1    C   30  15  55   0.068   0.38   0.008   1.09    0.200
%   2   CL   37  30  33   0.095   0.41   0.019   1.31    0.258
%   3    L   40  40  20   0.078   0.43   0.036   1.56    1.042
%   4   LS   13  81   6   0.057   0.43   0.124   2.28   14.592
%   5    S    4  93   3   0.045   0.43   0.145   2.68   29.700
%   6   SC   11  48  41   0.100   0.38   0.027   1.23    0.121
%   7  SCL   19  54  27   0.100   0.39   0.059   1.48    1.308
%   8   SI   85   6   9   0.034   0.46   0.016   1.37    0.250
%   9  SIC   48   6  46   0.070   0.36   0.005   1.09    0.021
%  10 SICL   59   8  33   0.089   0.43   0.010   1.23    0.071
%  11  SIL   65  17  18   0.067   0.45   0.020   1.41    0.450
%  12   SL   26  63  11   0.065   0.41   0.075   1.89    4.421
%-----------------------------------------------------------------------

% select van genuchten Parameters from table above to be plotted
% % Sand 
thr=0.045; % residual water content of the soil
ths=0.43;   % Porosity of the soil, water content at saturation
alpha=14.5;  % Air entry value in 1/m
n_vg=1.1;% 2.68;  % width ot the pore size distribution
ks= 29./(100*3600);% saturated hydraulic conductivity, in m/s
l_vg=0.5;
m_vg=1 - 1./n_vg;
psi_pwp=150;
psi_fc=0.68;
th_star= (1./(1+(abs(psi_pwp).*alpha).^n_vg)).^m_vg;
theta_pwp=thr+th_star*(ths-thr);
th_star= (1./(1+(abs(psi_fc).*alpha).^n_vg)).^m_vg;
theta_fc=thr+th_star*(ths-thr);


%Plot soil hydraulic functions

% Define array with soil water content to calculate the corresponding
% k(theta) and Psi(theta_l)
theta=[thr:0.0001:ths]; % soil water contents
dim=length(theta); % size of the vectors
psi=zeros(dim,1); % Initialize soil water potentials
c=zeros(dim,1); % Initalize soil water capacity, slope of the retention curve c=d theta/d Psi
k=zeros(dim,1);% Initalize array with soil hydraulic conductivity values

% Calculates Psi and l
 m_vg = 1 - 1./n_vg;
 th_star=(theta-thr*ones(1,dim))/(ths-thr); %relative saturation
 % Calculate psi using the inverse formular
 psi = -1* ( (1 - th_star.^(1./m_vg))./ (th_star.^(1./m_vg)) ).^(1./n_vg) ./alpha; 
 % Calculate k as function of th_star
 k = ks .* th_star.^l_vg .* (1 - (1- th_star.^(1./m_vg)).^m_vg).^2;


%soil hydraulic conductivity


%figure;
hold
subplot(2,1,1);
semilogy(theta,-psi,'b-','linewidth',2);
hold on
semilogy(theta_pwp,psi_pwp,'go','linewidth',2);
semilogy(theta_fc,psi_fc,'go','linewidth',2);

xlabel('Soil water content [-]','fontsize',16);
ylabel('Psi [m]','fontsize',16);
ylim([0.001 1e10]);
set(gca,'linewidth',2, 'fontsize',16);

subplot(2,1,2);
semilogy(theta,k,'b-','linewidth',2);
xlabel('Soil water content [-]','fontsize',16);
ylabel('k [m/s]','fontsize',16);
set(gca,'linewidth',2, 'fontsize',16);
