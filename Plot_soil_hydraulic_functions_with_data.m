% function to plot soil hydraulic functions fitted to observed data in
% three different catchments

% Read data files 
% % Sand 
infile='Wollefsbach.csv';
data= readtable(infile,'Delimiter', ';');

% Data from experiments with soil cores
tension_theta= table2array(data(:,{'Tension_theta'})); % tensions in log(psi) in cm
theta_obs= table2array(data(:,{'Theta'})); % soil moisture in volume percent
tension_K= table2array(data(:,{'Tension_K'})); % tensions of experiments to determin hydraulic conductivity
K_obs= table2array(data(:,{'K'})); % soil hydraulic conductivity
 
%Initialise arrays 
PSI_PF=10*ones(length(tension_theta),1);
PSI_K=10*ones(length(tension_K),1);

%Calculate matric potentials from tensions
for i=1:length(tension_theta)
     PSI_PF(i)=PSI_PF(i).^tension_theta(i);
end
for i=1:length(tension_K)
     PSI_K(i)=PSI_K(i).^tension_K(i);
end

% Insert van Genuchten Mualem parameter from
% "Teaching_samples_van_Genuchten_Texture_and_more_new.xlsx"
% Currently Wollefsbach
thr=0.01; % residual water content of the soil
ths=0.416; % Porosity of the soil, water content at saturation
alpha=2.029;  % Air entry value in 1/m
n_vg=1.211;%width ot the pore size distribution
ks=9.10E-05;% saturated hydraulic conductivity, in m/s
l_vg=0.5;
m_vg=1 - 1./n_vg;
% Determine FC and PWP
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


%plotting 


%figure;
hold
subplot(2,2,1);
semilogy(theta,-psi,'b-','linewidth',2);
hold on
semilogy(theta_pwp,psi_pwp,'go','linewidth',2);
semilogy(theta_fc,psi_fc,'go','linewidth',2);
semilogy(theta_obs/100,PSI_PF/100,'rx','linewidth',2);
legend('Fit_V_G','PWP','FC','DATA');
title(infile);
xlabel('Soil water content [-]','fontsize',16);
ylabel('Psi [m]','fontsize',16);
ylim([0.001 1e10]);
set(gca,'linewidth',2, 'fontsize',16);

subplot(2,2,2);
semilogy(theta,k,'b-','linewidth',2);
xlabel('Soil water content [-]','fontsize',16);
ylabel('k [m/s]','fontsize',16);
set(gca,'linewidth',2, 'fontsize',16);

subplot(2,2,3);

loglog(-psi,k,'b-','linewidth',2);
hold on;
loglog(PSI_K/100,K_obs,'rx','linewidth',2);
xlabel('PSI [m]','fontsize',16);
ylabel('k [m/s]','fontsize',16);
set(gca,'linewidth',2, 'fontsize',16);
