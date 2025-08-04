% Predicts outflow from a flood defense reservoir using iterative finite
% difference
% Necessary Input: reservoir inflow 

% Unit system that is used
% time in s
% lenghts in m 

%variables
% Fluxes
%   In and Outflow m3/s
% States
%   Reservoir Volume S in m3
% Water level

%%% We assume a power law between water level h and storage volume s
% h=a*s^b
%%% Relation between release and h
% Q_out= my* A *sqrt(2gh)

%parameters
%  Volume height relation analytical or from hydraulic calculation
%  Runoff coefficient of outlet my
%  Cross section of outlet A_out
%  Height of the reservoir Dam_height



clear all;
close all;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Initialise input, model parameter and initial states
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% input discharge time series/designflood 
Inflow= readtable('Reservoir_inflow_data.csv','Delimiter', ';');
% define the runoff column as vector
time= table2array(Inflow(:,{'Time'}));
Q_in= 1.5*table2array(Inflow(:,{'Inflow'}));

% Set model parameters and inital state in code in code (more elegant to read them from input data
% files
my=0.6; % runoff coefficient of bottom outlet
A_out=2;  % Cross section area of bottom outlet
A_spill=1; % Cross section area of spill way
Dam_height=9 ;% dam height in m
Q_out_max=18; % Hydraulic Capacity of downstream channel == 2 years flood 
h_spill=7.5; % threshold to switch on spill way
my_spill=0.5; % runoff coefficient of bottom outlet
    
%%% We assume a power law between water level h and storage volume s
% h=a*s^b
a= 0.018;% power law factor (1/m2)^-b
b=0.5; % exponent
g=9.81; % acceleration of the earth m/s2
dt=3600;% time step
threshold =0.01;


% Input
% read input
% Plot reservoir characteristictis
hh=[0:0.1:Dam_height];
S=(1/a*hh).^(1/b);
QR=my*A_out*(2*g*hh).^0.5;
hh_spill=hh-h_spill*ones(1,length(hh));
hh_spill(find(hh_spill <0))=0;
QS=my_spill*A_spill*(2*g*hh_spill).^1.1;
figure; % figure
subplot(2,2,1);
plot(hh,S,'r --', 'linewidth',2);
xlabel( 'Water level h [m]','fontsize',16);
ylabel( 'Storage Volume S [m^3]','fontsize',16);
set(gca,'fontsize',16);
title(['h =', num2str(a), '*S**',num2str(b)]);
subplot(2,2,2);
plot(hh,QR,'r --', 'linewidth',2);
xlabel( 'Water level h [m]','fontsize',16);
ylabel( 'Release Q [m^3/s]','fontsize',16);
set(gca,'fontsize',16);
title(['Cross section  ', num2str(A_out), 'm^2,  runoff coefficient ' num2str(my)]);
subplot(2,2,3);
plot(hh,QS,'g --', 'linewidth',2);
xlabel( 'Water level h [m]','fontsize',16);
ylabel( 'Spill way Q [m^3/s]','fontsize',16);
set(gca,'fontsize',16);
title(['Cross section  ', num2str(A_spill), 'm^2,  runoff coefficient ' num2str(my_spill)]);
subplot(2,2,4);
plot(hh,QS+QR,'b --', 'linewidth',2);
xlabel( 'Water level h [m]','fontsize',16);
ylabel( 'Spill way Q [m^3/s]','fontsize',16);
set(gca,'fontsize',16);



% Intialise variables as vector, same length as input time series
ntime=length(time);
s=zeros(ntime,1); % storage volume
h=zeros(ntime,1); % water level
Q_out=zeros(ntime,1); % Release
Q_b=zeros(ntime,1); % Bottom Release
Q_spill=zeros(ntime,1); % spillway release



% Intial state assuming steady state and Q_out 
%Q_in=[Q_in(1);Q_in];
Q_out(1)=Q_in(1);
Q_b(1)=Q_in(1);
Q_spill(1)=0;
%Q_out=[Q_out_ini;Q_out];
h(1)=(Q_out(1)/(my*A_out))^2/(2*g);
s(1)=(h(1)/a)^(1/b);
eps=0.1;

iterations=[];
for i=1:ntime-1 %time loop
    % reservoir outflow from water water balance
    Q_out(i+1)=Q_out(i);
    Q_spill(i+1)=Q_spill(i);
    Q_spill_it=Q_spill(i);
    it=1;
    while eps > threshold
        s(i+1)=s(i)+dt*0.5*(Q_in(i+1)+Q_in(i)-Q_out(i+1)-Q_out(i));
        if s(i+1) <0
           s(i+1)=0;
           Q_out(i+1)=0;
        end
        h(i+1)=a*s(i+1)^b;
        Q_b_it=my*A_out*sqrt(2*g*h(i+1));
        if h(i+1)> h_spill
            Q_spill_it=my_spill*A_spill*(2*g*(h(i+1)-h_spill))^1.1;
        end
        Q_out_it=Q_b_it+Q_spill_it;
        eps=abs(Q_out_it-Q_out(i+1))/Q_out(i);
        Q_out(i+1)=Q_out_it;
        Q_b(i+1)=Q_b_it;
        Q_spill(i+1)=Q_spill_it;

        %display([Q_out_it i]);
        it=it+1;
    end
    iterations=[iterations it];
    eps=0.1;
end


% % Plot water balance time series
figure; % figure
subplot(2,1,1);
h1=plot(time,Q_in,'r-', 'linewidth',2);
hold on;
h2=plot(time,Q_out,'b-', 'linewidth',2);
h3=plot([time(1) time(ntime)],[Q_out_max Q_out_max],'r --', 'linewidth',2);
xlabel( 'time [h]','fontsize',16);
ylabel( 'Q [m^3/s]','fontsize',16);
xlim([1 ntime]); % sets axis limits 
legend('Inflow', 'Release','Channel capacity');
set(gca,'fontsize',16);
subplot(2,1,2); % tells matlab that the figure consists of 3 plots in a column
plot(time,h,'r-', 'linewidth',2);
hold on;
plot([time(1) time(ntime)],[Dam_height Dam_height],'r --', 'linewidth',2);
plot([time(1) time(ntime)],[h_spill h_spill],'g --', 'linewidth',2);
xlabel( 'time [h]','fontsize',16); % xlabel with fontsize 16 ppt
ylabel( 'water level h [m]','fontsize',16); % ylabel with fontsize 16 ppt
set(gca,'fontsize',16); % sets fonstsize of the current axis to 16 ppt 
legend('Water level', 'Dam height', 'Spillway' );
xlim([1 ntime]); % sets axis limits 
% subplot(3,1,3); % start of second plot
% plot(time,s,'r-', 'linewidth',2);
% xlabel( 'time [h]','fontsize',16);
% ylabel( 'storage [m^3]','fontsize',16);
% set(gca,'fontsize',16);
% xlim([1 ntime]); % sets axis limits 

figure; % figure
bar(time(2:ntime)',iterations);
xlabel( 'time step [-]','fontsize',16);
ylabel( 'Number of iterations [-]','fontsize',16);
set(gca,'fontsize',16);