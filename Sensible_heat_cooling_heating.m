% Routine to calculate steady state heating of the lower atmosphere zL =20
% assume that steady state longwave emmission is 60% of net short wave radiation 
% neglect downward long wave radiation in radiation balance and soil heat
% flux
% assume that H(zL)=(1-heat_storage*H(z0))
% Given
Rg=800; % Global short wave radiation in Wm2
albedo=0.3 % albedo of sealed surface, open water is 0.3
fak=0.6; % Partitioning of shortwave net radiation into longwave net radiation 
bowen=0.1; %Bowen ratio at sealed surface
zL=100;
rho_air=1; %density of air
c_air=1004;% Heat capacity of dry air J/kgK 
dt=3600;
eps=0.9;
sigma=5.6e-8;
heat_storage=0.85; % amount of H stored in air

% Longwave radiation and surface Temperature
Ts=(Rg*(1-albedo)*fak/(eps*sigma))^0.25;


% Sensible heat flux
H=Rg*(1-albedo)*(1-fak)/(1+1/bowen);

% calculate steady state Heat absorption in air layer in J;
E=H*heat_storage*dt;

% Calculate Temperature change in dt
delta_T=E/(rho_air*c_air*zL);

display('albedo, Bowen ratio  heat_storage');
display([num2str(albedo) ',   ' num2str(bowen) ',   ' num2str(heat_storage) ]);
display('Surface Temperature K');
display(num2str(Ts));
display('Sensilble heat flux');
display(num2str(H));
display('Temperature increase in K ');
display(num2str(delta_T));