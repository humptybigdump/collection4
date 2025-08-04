function [f,a]=plot_rk2_stab(sigma,beta)
%
% use: [h]=plot_rk2_stab(alpha,beta)
%
% plots the stability region of rk2
% & the eigenvalues of the advection-diffusion operator
%   for given parameters "sigma" (cfl no.) & "beta" (diffusion no.)
%
% returns the handle of the figure and its axis in
% "f" and "h"
%
linewidth=2;
fontsize=20;
symbolsize=4;
%
n=2000;
theta=2*pi*(0:n)/n;
%theta=pi/2
%-----------------------------------------------
% the following code is obtained from maple:
%-----------------------------------------------
s1=-1+sqrt(2*cos(theta)+2*i*sin(theta)-1);
%-------------------------------------------------------------------
s2=-1-sqrt(2*cos(theta)+2*i*sin(theta)-1);
%---------------------------------------------------------------------
ymin=-3;
ymax=3;
xmin=-3.5;
xmax=1;
%
f=figure;a=axes;hold on;
plot(real(s1),imag(s1),'r.','MarkerSize',symbolsize);
plot(real(s2),imag(s2),'r.','MarkerSize',symbolsize);
%
%now: the eigenvalues of the adv-diff operator:
eigv=2*beta*(cos(theta)-1)+i*sin(theta)*(-sigma);
plot(real(eigv),imag(eigv),'k-');
%
% add the y=0 and x=0 axes:
plot([xmin xmax],[0 0],'k--');
plot([0 0],[ymin ymax],'k--');
%
%add some labels:
t=text(-1.5,2,'stability of RK2','Color','r');
t=text(0,.1,'eigvals','Color','k');
set(t,'HorizontalAlignment','left')
%
set(a,'DataAspectRatio',[1 1 1]);
set(a,'TickDir','out','Box','off');
set(a,'XLim',[xmin,xmax],'YLim',[ymin,ymax]);
title('stable?')
%------------------------------
