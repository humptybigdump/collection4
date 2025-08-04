clear all;
%
% plots the stability region of rk3, rk2, euler-explicit
linewidth=2;
fontsize=14;
symbolsize=4;
set(0,'DefaultAxesFontName','Helvetica','DefaultAxesFontSize',fontsize);
%
n=2000;
theta=2*pi*(0:n)/n;
%theta=pi/2
%-----------------------------------------------
% RK3 - the following code is obtained from maple:
%-----------------------------------------------
 s1 = (-1+3.*cos(theta)+(0.+i*3.).*sin(theta)+sqrt(2-6.*cos(theta)+(0.+i*-6.).*sin(theta)+9.*(cos(theta)+(0.+i*1.).*sin(theta)).^2)).^(1./3.)-1./((-1+3.*cos(theta)+(0.+i*3.).*sin(theta)+sqrt(2-6.*cos(theta)+(0.+i*-6.).*sin(theta)+9.*(cos(theta)+(0.+i*1.).*sin(theta)).^2)).^(1./3.))-1;
%-------------------------------------------------------------------
s2=-(-1+3*cos(theta)+(0.+i*3.).*sin(theta)+sqrt(2-6*cos(theta)+(0.+i*-6.).*sin(theta)+9*(cos(theta)+(0.+i*1.).*sin(theta)).^2)).^(1./3.)/2+1./((-1+3*cos(theta)+(0.+i*3.).*sin(theta)+sqrt(2-6*cos(theta)+(0.+i*-6.).*sin(theta)+9*(cos(theta)+(0.+i*1.)*sin(theta)).^2)).^(1./3.))/2-1+(0.+i*-1./2.)*sqrt(3.)*((-1+3*cos(theta)+(0.+i*3.)*sin(theta)+sqrt(2-6*cos(theta)+(0.+i*-6.)*sin(theta)+9*(cos(theta)+(0.+i*1.)*sin(theta)).^2)).^(1./3.)+1./((-1+3*cos(theta)+(0.+i*3.)*sin(theta)+sqrt(2-6*cos(theta)+(0.+i*-6.)*sin(theta)+9*(cos(theta)+(0.+i*1.)*sin(theta)).^2)).^(1./3.)));
%-------------------------------------------------------------------
s3=-(-1+3*cos(theta)+(0.+i*3.)*sin(theta)+sqrt(2-6*cos(theta)+(0.+i*-6.)*sin(theta)+9*(cos(theta)+(0.+i*1.)*sin(theta)).^2)).^(1./3.)/2+1./((-1+3*cos(theta)+(0.+i*3.)*sin(theta)+sqrt(2-6*cos(theta)+(0.+i*-6.)*sin(theta)+9*(cos(theta)+(0.+i*1.)*sin(theta)).^2)).^(1./3.))/2-1+(0.+i*1./2.)*sqrt(3.)*((-1+3*cos(theta)+(0.+i*3.)*sin(theta)+sqrt(2-6*cos(theta)+(0.+i*-6.)*sin(theta)+9*(cos(theta)+(0.+i*1.)*sin(theta)).^2)).^(1./3.)+1./((-1+3*cos(theta)+(0.+i*3.)*sin(theta)+sqrt(2-6*cos(theta)+(0.+i*-6.)*sin(theta)+9*(cos(theta)+(0.+i*1.)*sin(theta)).^2)).^(1./3.)));
%---------------------------------------------------------------------
%-----------------------------------------------
% RK2 - the following code is obtained from maple:
%-----------------------------------------------
s1a=-1+sqrt(2*cos(theta)+2*i*sin(theta)-1);
%-------------------------------------------------------------------
s2a=-1-sqrt(2*cos(theta)+2*i*sin(theta)-1);
%---------------------------------------------------------------------
ymin=-3;
ymax=3;
xmin=-3.5;
xmax=1;
%
f=figure;a=axes;hold on;
% RK3:
plot(real(s1),imag(s1),'r.','MarkerSize',symbolsize);
plot(real(s2),imag(s2),'r.','MarkerSize',symbolsize);
plot(real(s3),imag(s3),'r.','MarkerSize',symbolsize);
% RK2:
plot(real(s1a),imag(s1a),'b.','MarkerSize',symbolsize);
plot(real(s2a),imag(s2a),'b.','MarkerSize',symbolsize);
%
% Euler:
plot(-1+cos(theta),sin(theta),'k.','MarkerSize',symbolsize);

%
% add the y=0 and x=0 axes:
plot([xmin xmax],[0 0],'k--');
plot([0 0],[ymin ymax],'k--');
%
%mark the minimum (negative) real value:
plot([-2.51 -2.51],[0 -.25],'k-');
t=text(-2.51,-.3,'-2.51','FontSize',fontsize);
set(t,'HorizontalAlignment','right')
%mark the largest/smallest intersection with imaginary axis:
plot([0 +.3],[-sqrt(3) -sqrt(3)],'k-');
t=text(+.35,-sqrt(3),'-1.73','FontSize',fontsize);
set(t,'HorizontalAlignment','left')
plot([0 +.3],[+sqrt(3) +sqrt(3)],'k-');
t=text(+.35,+sqrt(3),'1.73','FontSize',fontsize);
set(t,'HorizontalAlignment','left')
%add some labels:
t1=text(-1.1,2.6,'RK3','Color','r','FontSize',fontsize);
t2=text(-1,1.85,'RK2','Color','b','FontSize',fontsize);
t3=text(-1.4,.65,'Euler expl.','Color','k','FontSize',fontsize);
%set(t,'HorizontalAlignment','left')
%
set(a,'DataAspectRatio',[1 1 1]);
set(a,'TickDir','out','Box','off');
set(a,'XLim',[xmin,xmax],'YLim',[ymin,ymax]);
title('stability region of different time discretization schemes');
xlabel('Re(\Omega\Delta t)');
ylabel('Im(\Omega\Delta t)');
%------------------------------
iprint=0;
if iprint==1
  figure(f);
  print -depsc all_time_stable.eps
end