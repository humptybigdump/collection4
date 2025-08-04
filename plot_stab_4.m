clear all;
linewidth=2;
fontsize=20;
symbolsize=8;
set(0,'DefaultAxesFontName','Helvetica','DefaultAxesFontSize',fontsize);
%-----------------------------------------------------------------------
% stability diagram of 
% a one-dimensional, advection-diffusion equation
% using 2nd order finite-differences.
%
%
sigma_vec=[.05 .05 .1 .2 .6 .4 .4];
beta_vec=[0   .1  .1  .2 .1 .3 .05];
stab_vec=[0   1   1   1  0  1 0];
%---------------------------------------------
% plot a diagram in beta-sigma plane, showing:
% (i) the numerical observation of stability/instability as markers
% (ii) the theoretical limits for stability/instability as lines
%
%---------------------------------------------
f1=figure;a1=axes;hold on;
%
for ii=1:length(sigma_vec)
  if stab_vec(ii)==1 %stable
    marker='o';
  else  %unstable
    marker='x';
  end
  plot(sigma_vec(ii),beta_vec(ii),...
       marker,'MarkerFaceColor','none','MarkerSize',symbolsize);
end
sigma=[0 3]
plot(sigma,0.5*ones(size(sigma)),'r-','Linewidth',linewidth);
nb=50;
sigma=1.5*((1:nb)-1)/nb;
plot(sigma,0.5*sigma.^2,'b-','Linewidth',linewidth);
plot([1 1],[0 3],'g--','Linewidth',linewidth);
%
text(1.05,0.05,'\sigma=1','FontSize',fontsize,'Color','g')
text(.2,0.55,'2\beta=1','FontSize',fontsize,'Color','r')
text(.6,0.1,'\sigma^2=2\beta','FontSize',fontsize,'Color','b')
%
text(.1,0.25,'stable','FontSize',fontsize)
%
text(.8,0.2,'unstable','FontSize',fontsize)
text(.5,0.7,'unstable','FontSize',fontsize)
text(1.05,0.7,'unstable','FontSize',fontsize)
%
set(a1,'TickDir','out','Box','on','XGrid','on','YGrid','on');
set(a1,'XLim',[0 1.5],'YLim',[0 1]);
xlabel('\sigma');
ylabel('\beta');
%title('stability of linear adv-diff equation, central/explicit','FontSize',12);
%---------------------------------------------
iprint=0;
if iprint==1
  figure(f1);
  print -depsc advdiff1d_stab.eps
end