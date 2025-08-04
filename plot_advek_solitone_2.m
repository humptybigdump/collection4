clear all;
%close all;
% set model parameters

D=10e-2; % dispersion coefficient
bla=50000;
v=1e-2; % average transport velocity
t=500*[1:1:2000];
x=[-10:0.5:3000];

% Simulates solute transport under steady state conditions


figure;
for i=1:length(t)
   c=1/(sqrt(4*pi*D*bla))*exp(-((x-v*t(i)).*(x-v*t(i)))/(4*D*bla));
   plot(x,c,'linewidth',2);
   xlabel('x ','fontsize',16);
   ylabel('???? ','fontsize',16);
    set(gca,'fontsize',16);
    M(i) = getframe(gcf);;
end 

