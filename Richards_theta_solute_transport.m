       
% solves 1d Richards eq. using Predictor corrector scheme
% Define grid z positive upward 
% psi negative in soil hydraulic potential Phi=Psi+z 
% ibtyp boundary condition type 1, flux, 2 potential, 3 zero gradient

% Define simulation Domain & list of variables

close all;
% Initialisation block
fid=fopen('richards_input_test.dat');

z=[0:-0.05:-1.5]';
dim=length(z);
%close all;
% allocate memory anphid define variables soil hydraulic variables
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

% solute transport variables
Conc=zeros(dim,1); % concentration of solutes in the dry mass
C_water=zeros(dim,1); % concentration of solutes in the water phase
Ret=zeros(dim,1); % Retardation coefficient of solutes 
Lambda=zeros(dim,1);% % Reaction rate to for methabolic transformation

% array containing soil moisture from richards eq. to be dumped in file theta_out_richards
theta_ar=[]; 
q_ar=[]; % array for plotting of darcy fluxes
time_v=[]; ; % array containing simulation times

%--------------------------------------------------------------------------



inistate_file=fgetl(fid); %contains initial states either soil moisture or matric potential
iniconcentration_file=fgetl(fid); %contains initial concentration of solute in soil
soilpara_file=fgetl(fid); %contains soil hydraulic parameters, Diffusion/Dispersion coefficient, retardation factor and degradation constant, depth assigment
precip_file=fgetl(fid); %contains precipitation data and concentration of solute
etp_file=fgetl(fid); %contains potential evoporation data
i_inits=fgetl(fid); %defines type of initial state for soil water dynamics (psi or theta)
t_ends=fgetl(fid); %end of simulation time 
dtcs=fgetl(fid) %  time step control for courant criterion
theta_out_richards=fgetl(fid); 
end_conc_file=fgetl(fid);% final soil moisture profile
fclose(fid);

% convert to integer
i_init=sscanf(i_inits(1), '%i');
t_end=sscanf(t_ends, '%i');
dtc=sscanf(dtcs(1:4), '%f');

%Esoil=sscanf(Esoils(1:3), '%f');
%Esoil=Esoil/(3600*1000);

% read soil types from a file in array para 
[thr ths alpha n_vg ks stor istyp l_vg Disp Ret Lambda rho]=soilpara(soilpara_file,dim,z);

% read intial state from file in array init
[theta psi]=readini_state(inistate_file, i_init,z,dim); % soil water
Conc=readini_conc(iniconcentration_file,z,dim); %solute concentration in kg/kg dry mass
for i=1:dim
  C_water(i)=rho(istyp(i)).*Conc(i)./(theta(i)*1000);
end
% Calculate initial concentration in the soil water
%thetafin=readfinal_state(end_state_file);% in kg /m3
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

%--Initialisation of precipitation and ET input----------------------------
% read precipitation data from file
[prec_c]=read_precip_new(precip_file); 
prec=prec_c(:,2);
C_in=prec_c(:,3);
% read ETP data from file
[etp_c]=read_etp_new(etp_file);
etp=etp_c(:,2);
%--------------------------------------------------------------------------

% set starttime%
time=prec_c(1,1);
t_end=t_end+time;
time_v=[];
t_boundary=prec_c(:,1); % timesteping of boundary data
i_time=1; % time step counter

%----- Set  boundary conditions
% upper boundary
psipot=0;
%psi_pot=0.; % set to zero for switch to saturated conditions
psi_u=psipot;
qb_u=-0.5*(prec(1)+prec(2));% potential flux at upper boundary calculate from Precipitation
C_inu=0.5*(C_in(1)+C_in(2));% Concentration at upper boundary
if theta(1) >= ths(istyp(1));
    ibtyp_u=2;
    psinew=psipot;
else 
    ibtyp_u=1;
end
% lower boundary
ibtyp_l=3; % lower boundary condition 1 flux, 2 Psi, 3 free drainage
qb_l=-k(dim-1); % free drainage condition at lower boundary


%time loop
figure

while time < t_end
% --- solve Richards equation  
    phi=psi+z; % calculate hydraulic potential
   %compute water fluxes at inner nodes
   q=darcy(phi,k,dim,dz);
   % time step control 0.6* courant condition 
   maxq=max(abs(qb_u),max(abs(q))); %find maximum water flux
   dtcour=0.1*min(abs(dz))/maxq; % 
   dt=min(dtc,dtcour); %time step is minimum of dtc and dtcour
   % Predictor step wih half of the time step with, to calculate k psi at
   % t+0.5 dt
   theta_new=euler_th(theta,q,ibtyp_u,qb_u,ibtyp_l,qb_l,istyp,thr,ths,dz,0.5*dt,dim);
   % calculate new psi at intermediate state
    [psi c]=psi_theta(theta_new,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);
   % calculate hydraulic conductivity at intermediate state
   k=k_psi(psi,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);
   % calculate flux using k at intermediate state
   q=darcy(phi,k,dim,dz);
  
   % corrector step with full time step width and update parameters at
   % t+0.5 dt
    theta_new=euler_th(theta,q,ibtyp_u,qb_u,ibtyp_l,qb_l,istyp,thr,ths,dz,dt,dim);
   % calculate new psi at intermediate state
   [psi c]=psi_theta(theta_new,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);
   % calculate hydraulic conductivity at new state
   k=k_psi(psi,thr,ths,alpha,n_vg,ks,stor,istyp,l_vg,dim,z);
   %end;
   % simulate solute transport with pure advection
   C_water=Solute_transport_first_order(C_inu, C_water, q, theta, Disp, Ret, Lambda, z, istyp, dt);
   time=time+dt;
   theta=theta_new;

 %---- Update of boundary conditions
   % Find actual position in boundary conditions time series
   ipos=max(find(t_boundary <= time));
   
   % actual flux at upper boundary, linear interpolation between 2 time
   % steps 
   qb_u=-0.5*(prec(ipos)+prec(ipos+1));
   C_inu=0.5*(C_in(ipos)+C_in(ipos+1));% Concentration at upper boundary
   display(time);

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
     qb_u=0.5*(etp(ipos)+etp(ipos+1));
   end
   if ibtyp_l==3; 
       qb_l=-k(dim-1);
   end
   subplot(2,2,1);
   h1=plot(theta,z,'b-','linewidth',2);
   title(['time' num2str(time) ' s' ],'fontsize',14);
   xlabel('Theta [-]','fontsize',14);
   ylabel('z [m]','fontsize',14);
  % legend([h1 h2],'Richards', 'Particle','fontsize',14);
   xlim([thr(istyp(1)) ths(istyp(1)) ]);
   ylim([-0.5 0]);
   set(gca,'fontsize',14,'linewidth',2);
   subplot(2,2,2);
   h1=plot(C_water,z,'b-','linewidth',2);
   title(['time' num2str(time) ' s' ],'fontsize',14);
   xlabel('C_w [kg/m^3]','fontsize',14);
   ylabel('z [m]','fontsize',14);
  ylim([-0.5 0]);
   % legend([h1 h2],'Richards', 'Particle','fontsize',14);
   %xlim([thr(istyp(1)) ths(istyp(1)) ]);
   set(gca,'fontsize',14,'linewidth',2);
   
   subplot(2,2,3)
   h1=plot(q',z(1:dim-1),'b-','linewidth',2);
   xlabel('Flux [m/s] ','fontsize',14);
   ylabel('z [m]','fontsize',14);
   legend([h1 ],'Darcy flux');
   set(gca,'fontsize',14,'linewidth',2)
   ylim([-0.5 0]);
 % Counters for plotting
   i_time=i_time+1;
    
   MM(i_time)=getframe;
   time_v=[time_v time];
   theta_ar=[theta_ar theta]; %save soil moisture from richards model to array
   q_ar=[q_ar q']; %save darcy flux q to array

end % end of Time loop
% plot final observed state
 figure;
%     subplot(2,1,1);
%     h1=plot(theta,z,'b-','linewidth',2);
%     hold on; 
%     h3=plot(thetafin(:,2),-thetafin(:,1),'go','linewidth',2);
%     h4=plot(thetafin(:,3),-thetafin(:,1),'ko','linewidth',2);
%     hold off;
%     title(['time' num2str(time) ' s' ],'fontsize',14);
%     xlabel('Theta [-]','fontsize',14);
%     ylabel('z [m]','fontsize',14);
%     legend([h1 h3 h4 ],'Richards eq.', 'Obs. final','Obs. initial','fontsize',14);
%     set(gca,'fontsize',14,'linewidth',2);
ip=find(z > -1.5);
%subplot(2,1,2);
pcolor(time_v,z(ip),theta_ar(ip,:));
shading flat;
colorbar ;
caxis([min(min(theta_ar)), max(max(theta_ar))]); 
xlabel ('time [s]','fontsize',14);
ylabel ('depth [m]','fontsize',14);
set(gca,'linewidth',1,'fontsize',14);

% moist_obs=dlmread('soil_moisture_9-10_mai.csv');
 iplot=find(prec_c(:,1)<=time);
% depth=[-0.025 -0.05 -0.1]';
% idepth=[];
% for i= 1:length(depth) 
%     idepth =[idepth;find(z==depth(i)) ] ;
% end
%figure;
% subplot(2,1,1)
% bar(prec_c(iplot,1),prec_c(iplot,2)*3600*1000,1);
% xlabel('time [s] ','fontsize',14);
% ylabel('Prec. intensity [mm/h]','fontsize',14);
% xlim([0 time]);
% set(gca,'fontsize',14,'linewidth',2);

% subplot(3,1,2)
% plot(time_v/3600,theta_ar(idepth,:),'linewidth',2);
%  hold on;
%  plot(moist_obs(:,1)*60/3600,moist_obs(:,2:3)/100,'ro');
%  xlabel('time [h] ','fontsize',14);
% xlabel('time [h] ','fontsize',14);
% ylabel('Theta [-]','fontsize',14);
% set(gca,'fontsize',14,'linewidth',2);
% % 
% % iplot=find(prec_c(:,1)<=time);
% % depth=[-0.1 -0.15 -0.2]';
% % idepth=[];
% % for i= 1:length(depth) 
% %     idepth =[idepth;find(z==depth(i)) ] ;
% % end
% subplot(3,1,3)
% plot(time_v/3600,thetap_ar(idepth,:),'linewidth',2);
%  hold on;
%  plot(moist_obs(:,1)*60/3600,moist_obs(:,2:3)/100,'ro');
%  xlabel('time [h] ','fontsize',14);
% ylabel('Theta [-]','fontsize',14);
% set(gca,'fontsize',14,'linewidth',2);



    % model output
% fid1=fopen(theta_out_richards,'w');
% fprintf(fid1,'# soil moisture from richards model \n');
% fprintf(fid1,'# first line is simulation time in s, the first value 0 is a dummy value \n');
% fprintf(fid1,'# first column containst the grid coordinates\n');
% fprintf(fid1,'# higher columns are soil moisture profiles at time steps \n');
% fprintf(fid1,'# delimiter is one blank \n');
% fclose(fid1);

%dlmwrite(theta_out_richards,[[0 time_v];[z theta_ar]],'-append','delimiter',' ','precision','%7f');
dlmwrite(theta_out_richards,[z theta],'-append','delimiter',' ','precision','%7f');
dlmwrite(end_conc_file,[z C_water],'-append','delimiter',' ','precision','%7f');


% Calculate mass balance
[l j]=size(theta_ar); 
delta_th=sum((theta_ar(:,j)-theta_ar(:,1)))*dz(1);
disp('Total soil moisture change'); 
disp(delta_th); 
net_upper_flux=sum(0.5*(q_ar(1,2:j)+q_ar(1,1:j-1)).*diff(time_v));
net_lower_flux=sum(0.5*(q_ar(dim-1,2:j)+q_ar(dim-1,1:j-1)).*diff(time_v));
net_precip=sum(0.5*(prec(1:ipos)+prec(2:ipos+1)).*diff(t_boundary(1:ipos+1)));
disp('net_upper_flux'); 
disp(net_upper_flux); 
disp('net_lower_flux'); 
disp(net_lower_flux); 
disp('net_precip'); 
disp(net_precip); 



