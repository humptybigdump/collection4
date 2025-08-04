    
% solves 1d Richards eq. using Predictor corrector scheme
% Define grid z positive upward 
% psi negative in soil hydraulic potential Phi=Psi+z 
% ibtyp boundary condition type 1, flux, 2 potential, 3 zero gradient

clear all;
% Define simulation Domain & list of variables
z=[0:-0.05:-1.]';
%close all;
% allocate memory anphid define variables
dz= abs(diff(z)); % grid size
dim=length(z); % length of vector with grid nodes
istyp=ones(dim,1); % pointer on soil types
psi=zeros(dim,1); % Matric potential
th_star=zeros(dim,1); % relative saturation
theta=zeros(dim,1); % soil moisture
theta_new=zeros(dim,1); % soil moisture at new time level
psinew=zeros(dim,1); % matrix potential at new state
c=zeros(dim,1); % water capacity
k=zeros(dim,1);  % soil hydaulic conductivity  
q=zeros(dim-1,1); % water flux in the soil  
qgeo=zeros(dim-1,1);
theta_ar=[]; % array for plot of soil moisture
q_ar=[]; % array for plotting of darcy fluxes

%--------------------------------------------------------------------------

% Initialisation block
fid=fopen('richards_input.dat')


inistate_file=fgetl(fid); %contains initial states
soilpara_file=fgetl(fid); %contains soil hydraulic parameters and depth assigment
precip_file=fgetl(fid); %precipitation time step
i_inits=fgetl(fid); %defines type of initial state
t_ends=fgetl(fid); %end of time loop
Esoils=fgetl(fid); %constant Soil evaporation in case of zero precipitation
depth_file=fgetl(fid); % file containing depth of soil moisture probes
obssoilmoisture_file=fgetl(fid); % file containing obsereved soil moisture time series
fclose(fid);
dtc=100; % time step control for courant criterion
depth =load(depth_file);
soilmoist_obs=load(obssoilmoisture_file);      

% convert to integer
i_init=sscanf(i_inits(1), '%i');
t_end=sscanf(t_ends, '%i');
Esoil=sscanf(Esoils(1:3), '%f');
Esoil=Esoil/(3600*1000);

% read soil types from a file in array para 
[thr ths alpha n_vg ks stor istyp l_vg]=soilpara(soilpara_file,dim,z);
% read intial state from file in array init
[theta psi]=readini_state(inistate_file, i_init,z,dim);
%calculate psi from theta or theta from psi 
if i_init==1
  [psi c]=psi_theta(theta,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);
  psinew=psi;
else i_ini==2;
   psinew=psi;
  [theta c]=theta_psi(psi,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);  
end 
% calculate hydraulic conductivity
k=k_psi(psinew,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);

% read precipitation data from file
[prec_c]=read_precip(precip_file);
prec=prec_c(:,2);

% set starttime%
time=prec_c(1,1);
t_end=t_end+time;
time_v=[];
t_boundary=prec_c(:,1);
i_time=1; % time step counter

psipot=0;
psi_u=psipot;
qb_u=-0.5*(prec(1)+prec(2));% potential flux at upper boundary calculate from Precipitation   
qb_l=0;
% Set initial boundary conditions
if theta(1) >= ths(istyp(1));
    ibtyp_u=2;
    psinew=psipot;
else 
    ibtyp_u=1;
end
ibtyp_l=3; % switch for lower boundary 1 flux, 2 Psi, 3 free drainage
psi_pot=0.; % set to zero for switch to saturated conditions

%time loop
while time < t_end
   phi=psi+z; % calculate hydraulic potential
   %compute water fluxes at inner nodes
   q=darcy(phi,k,dim,dz);
   % time step control 0.6* courant condition 
   maxq=max(abs(qb_u),max(abs(q))); %find maximum water flux
   dtcour=0.6*min(abs(dz))/maxq; % 
   %dt=400;%min(dtc,dtcour); %time step is minimum of dtc and dtcour
   dt=min(dtc,dtcour); %time step is minimum of dtc and dtcour
   % Predictor step 
   psinew=euler_rc(psi,psi_u,c,q,ibtyp_u,qb_u,psipot,ibtyp_l,qb_l,dz,0.5*dt,k,stor,dim);
   % calculate new soil moisture at intermediate state
   [theta c]=theta_psi(psinew,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);  
   % calculate hydraulic conductivity at intermediate state
   k=k_psi(psinew,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);
   % calculate flux using k at intermediate state
   q=darcy(phi,k,dim,dz);
  
   % corrector step 
   psinew=euler_rc(psi,psi_u,c,q,ibtyp_u,qb_u,psipot,ibtyp_l,qb_l,dz,dt,k,stor,dim);
   % calculate new soil moisture at new state
   [theta c]=theta_psi(psinew,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);  
   % calculate hydraulic conductivity at new state
   k=k_psi(psinew,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);

   theta_ar=[theta_ar theta]; %save soil moisture to array
   q_ar=[q_ar q']; %save darcy flux q to array
   % update time step
   time=time+dt;
   psi=psinew;

   % find actual position in boundary conditions time series
   ipos=max(find(t_boundary <= time));
   % actual flux at upper boundary, linear interpolation between 2 time
   % steps 
   qb_u=-0.5*(prec(ipos)+prec(ipos+1));
   display(time);
   %display(theta(1:10));
   q_up(i_time)=qb_u-q(1);%runoff
   if q_up(i_time) < 0
       q_up(i_time) =0;
   end
    % switch of upper boundary conditions in case of saturation
   if theta(1) >= ths(istyp(1)); 
       ibtyp_u=2;
       psi_u=psipot;
   else 
       ibtyp_u=1;
   end
   if qb_u >= 0. 
     qb_u=Esoil;%1e-7;    
   end
    i_time=i_time+1;
    time_v=[time_v time];
end % end of Time loop
      
  [k j]=size(theta_ar); 

 
  figure;
  M=moviein(j);
  for ii=1:j
     subplot(2,1,1);
     plot(theta_ar(:,ii),z,'b-','linewidth',2);
     title(['time' num2str(time_v(ii)) ' s' ],'fontsize',14);
     xlabel('Theta [-]','fontsize',14);
     ylabel('z [m]','fontsize',14);
     xlim([0.0 0.5]);
     set(gca,'fontsize',14,'linewidth',2);
     subplot(2,1,2)
     M(ii)=getframe;
     plot(q_ar(:,ii),z(1:dim-1),'b-','linewidth',2);
     xlabel('Darcy flux [m/s] ','fontsize',14);
     ylabel('z [m]','fontsize',14);
     set(gca,'fontsize',14,'linewidth',2)
  end
%Movie(M); 

subplot(2,1,1);
hold on;
it=find(abs(soilmoist_obs(:,1)-t_end) <=1);      
h=plot(soilmoist_obs(it,2:6)/100,-depth','ro');
legend([h], 'Observed soil moisture' )
iplot=find(prec_c(:,1)<=time);

figure;
subplot(3,1,1)
bar(prec_c(iplot,1)/3600,prec_c(iplot,2)*3600*1000);
xlabel('time [h] ','fontsize',14);
ylabel('Prec. intensity [mm/h]','fontsize',14);
xlim([0 20]);
set(gca,'fontsize',14,'linewidth',2);
subplot(3,1,2)
plot(time_v/3600,q_up*3600*1000,'linewidth',2);
xlabel('time [h] ','fontsize',14);
ylabel('Runoff depth [mm/h]','fontsize',14);
xlim([0 20]);
set(gca,'fontsize',14,'linewidth',2);

subplot(3,1,3)
plot(time_v/3600,theta_ar,'linewidth',2);
xlabel('time [h] ','fontsize',14);
ylabel('Theta [-]','fontsize',14);
xlim([0 20]);
set(gca,'fontsize',14,'linewidth',2);


 figure;
ip=find(z > -0.5);
subplot(2,1,1);
pcolor(time_v,z(ip),theta_ar(ip,:));
shading flat;
colorbar ;
caxis([min(min(theta_ar)), max(max(theta_ar))]); 
xlabel ('time [s]','fontsize',14);
ylabel ('depth [m]','fontsize',14);
set(gca,'linewidth',1,'fontsize',14);

