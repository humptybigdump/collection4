function [C]=Solute_transport_first_order(C_in, C_water, q, theta, Disp, Ret, Lambda, z, istyp, dt);

%  Routine to simulate mass balance of a reactor reactor
% dC1/dt= v*dC1/dx -lambda *C1
%dC2/dt= v*dC2/dx +lambda *C1 - lambda2 *C2

% Define initial state
C=C_water;% concentration vectors
C_alt=C; % set old Concentration to actual concentration

 % upper boundary use input flux
C(1)=C_alt(1)-dt*q(1)/theta(1)*C_in-dt*C_alt(1)*Lambda(istyp(1)); 
if C(1) < 0
    C(1)=0;
end
C_alt(1)=C(1); % concentration at old time stept
% Lower boundary 
C(length(z))=C_alt(length(z))-dt*q(length(z)-1)/theta(length(z))*C_alt(length(z)-1);

% solve working equation 
for j=2:length(z)-1
   % numerical solution
   %C(j)=C_alt(j)-dt*q(j)/(Ret(istyp(j))*theta(j)*(z(j)-z(j-1)))*(C_alt(j)-C_alt(j-1))-dt*C_alt(j)*Lambda(istyp(j))
   C(j)=C_alt(j)-dt*q(j)/(Ret(istyp(j))*theta(j)*(z(j)-z(j-1)))*(C_alt(j)-C_alt(j-1))-dt*C_alt(j)*Lambda(istyp(j))...
   +2*Disp(istyp(j))/(Ret(istyp(j))*theta(j))*dt*(C_alt(j+1)-C_alt(j))/((z(j+1)-z(j-1))*(z(j+1)-z(j)))...
        -2*Disp(istyp(j))/(Ret(istyp(j))*theta(j))*dt*(C_alt(j)-C_alt(j-1))/((z(j+1)-z(j-1))*(z(j)-z(j-1)));
   % Assure that solution is realistic i.e. avoid negativconcentration
    if C(j) < 0
         C(j)=0;
    end
 end
  C_alt=C; % set old Concentration to actual concentration
end


