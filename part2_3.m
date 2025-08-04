clear all;close all;
markersize=4;
linewidth=2;
fontsize=16;
set(0,'DefaultAxesFontName','Helvetica','DefaultAxesFontSize',fontsize);
%-----------------------------------------------------
% "numerical fluid mechanics 1", Exercise 3 - part2
%
% finite-difference approximation of a first derivative 
% on a NON-uniform grid, for a periodic solution
%
%-----------------------------------------------------
many_plots=1;
%
%grid_type='uniform'
%grid_type='tanh-stretching'
grid_type='polynomial-stretching'
%
% domain boundaries: x \in [xa,xe]
xb=0;
xe=1.0;
xcenter=0.5; %<-this is where the function will have a strong variation
%
% number of grid points (start value)
%n=4;
n=16;
%nrefine=10; % grid-refinement study
nrefine=1; % NO grid-refinement study
%
% loop over refinement levels:
for ii=1:nrefine
  % the current number of grid points:
  n=n*2;
  nn(ii)=n;     
%
% A. define the grid.
%
% 1.) define a uniform vector of grid-node locations:
xuni=xb+(xe-xb)*(0:n-1)/n;
%
% 2.) introduce some stretching which locates more points around
% x=xcenter (i.e. map "xuni" to "x"):
if strcmp(grid_type,'uniform')
  x=xuni;
elseif strcmp(grid_type,'tanh-stretching')
  stretch=0.7; %stretching factor
  x=tanh(xuni/stretch)/2+(1-tanh((1-xuni)/stretch))/2;
  x(1)=0;
elseif strcmp(grid_type,'polynomial-stretching')
  a=3; %slope on boundary
  %a=2.3; %near-optimal value for n=32
  x=a*xuni+3*(1-a)*xuni.^2+2*(-1+a)*xuni.^3;
end
%
% 3.) assign the grid width (vector)
dx=diff(x); %<-equivalent to "x(2:end)-x(1:end-1)"
% the stretching ration "r":
r=dx(2:end)./dx(1:end-1);
rmax(ii)=max(r);
rmin(ii)=min(r);
%
if ~strcmp(grid_type,'uniform') & many_plots==1
  % *non*-unform: plot the grid-mapping used:
  f0=figure;a0=axes; hold on;
  plot(xuni,x,'ko');
  xlabel('uniform x locations');
  ylabel('x (mapped)');
  % plot the local grid-width:
  f0b=figure;a0b=axes; hold on;
  plot(x(2:end),dx,'ko');
  xlabel('x locations');
  ylabel('dx (grid width)');
  % plot the stretching ration "r":
  f0c=figure;a0c=axes; hold on;
  plot(x(2:end-1),r,'ko');
  xlabel('x locations');
  ylabel('r=dxip1/dxi');
  title('local stretching rate');
end
%
% B. define the function for which we want to compute a derivative  
%
% 1.) analytical function u(x):
s=0.1;
u=exp(-(x-xcenter).^2/s^2); %<-note: "u" is not exactly periodic
%
% 2.) the exact derivative (evaluated at points "x"):
du_ref=(-2*(x-xcenter)/s^2).*exp(-(x-xcenter).^2/s^2);
%
%
% the coefficients of the finite-difference approximation 
% in the interior of the domain:
%
% create vectors with coefficient values
% (corresponding to first lower, main, first upper diagonal, respectively)
va1=ones(n-1,1);
va2=ones(n,1  );
va3=ones(n-1,1);
%
for i=2:n-1
  dxi=x(i)-x(i-1);
  dxip1=x(i+1)-x(i);
  C=1/(dxi*dxip1*(dxi+dxip1));
  a1=-dxip1^2*C;
  a2=(dxip1^2-dxi^2)*C;
  a3=dxi^2*C;
  va1(i-1)=a1;
  va2(i  )=a2;
  va3(i  )=a3;
end
%
% assign the matrix "A" which when applied to the vector of function 
% values "u(x)" yields the approximation of the derivative, i.e.
% A.u = du
%
% note on matlab fct. "diag": "diag(v,k)" creates matrix with vector "v" on 
% k-th diagonal (k=0 being the main diagonal)
% remember: the size of the matrix created is "n+abs(k)" 
A=  diag(va2,0 );
A=A+diag(va1,-1);
A=A+diag(va3,+1);
%
% modify the matrix "A" for the specific finite-difference
% approximations at the boundary points: 
%
% a) lower boundary (at x=0):
A(1,:)=zeros(size(A(1,:))); %first blank out the first line of "A"
dxi=x(1)-(x(end)-xe);
dxip1=x(2)-x(1);
C=1/(dxi*dxip1*(dxi+dxip1));
a1=-dxip1^2*C;
a2=(dxip1^2-dxi^2)*C;
a3=dxi^2*C;
%
A(1,1)=a2;
A(1,2)=a3;
A(1,end)=a1;
% b) upper boundary (at x=xe):
A(end,:)=zeros(size(A(end,:))); %blank out the last line of "A"
dxi=x(end)-x(end-1);
dxip1=(x(1)+xe)-x(end);
C=1/(dxi*dxip1*(dxi+dxip1));
a1=-dxip1^2*C;
a2=(dxip1^2-dxi^2)*C;
a3=dxi^2*C;
A(end,end-1)=a1;
A(end,end)=a2;
A(end,1)=a3;
%
% finally, compute the derivative approx.:
% (note: the transpose "u'" is needed because 
% "u" is a row vector)
du=A*u';
%
% compute the error (vector):
err=du_ref'-du;
%
% compute different norms of the error:
max_err(ii)=max(abs(err));
rms_err(ii)=sqrt(mean(err.^2));
dx_max(ii)=max(abs(dx));
%
% normalize the errors with the max-abs of the reference value:
norm=max(abs(du_ref));
max_err_rel(ii)=max_err(ii)/norm; 
rms_err_rel(ii)=rms_err(ii)/norm; 
%
% output to screen:
disp(sprintf('# N max-dx max-err rms-err\n %d %g %g %g',...
             n,dx_max(ii),max_err_rel(ii),rms_err_rel(ii)));
%
%----------------------------------------------------------------
if many_plots==1
  % plot approx. vs. reference solution
  f1=figure;a1=axes; hold on;
  plot(x,du_ref,'ko');
  plot(x,du,'rx');
  title(sprintf('grid-type: %s, n=%d',grid_type,n));
  xlabel('x');
  ylabel('1st derivative');
  legend('exact derivative','approximation');
end
%----------------------------------------------------------------
% the exact *third* derivative (avaluated at points "x"):
d3u_ref=exp(-(x-xcenter).^2/s^2).*(4*(x-xcenter).*(3*s^2-2*x.^2+4*x*xcenter-2*xcenter^2))/s^6;
%----------------------------------------------------------------
if many_plots==1
  % plot error vs. location:
  f2=figure;a2=axes; hold on;
  plot(x,err/norm,'k-');
  %
  if strcmp(grid_type,'uniform')
    % for reference: plot dominant truncation error term
    plot(x,-((x(2)-x(1))^2/6)*d3u_ref/norm,'r--');
    legend('error of approx','dominant term in truncation error');
  else
    %% refer to formula (3.65) in script (§ 3.3.4)
    plot(x(2:end-1),-((dx(2:end).^2).*(1+r.^5)./(6*r.*(1+r))).*d3u_ref(2:end-1)/norm,'r--');
    legend('error of approx','dominant term in truncation error');
  end
  %
  title(sprintf('grid-type: %s, n=%d',grid_type,n));
  xlabel('x');
  ylabel('relative local error');
end
%----------------------------------------------------------------
end
%----------------------------------------------------------------
if nrefine>1
  % plot the convergence of the error with "n":
  f2=figure;a2=axes; hold on;
  plot(nn,max_err_rel,'ko-','MarkerSize',markersize,'LineWidth',linewidth);
  plot(nn,rms_err_rel,'bo-','MarkerSize',markersize,'LineWidth',linewidth);
  %
  plot(nn,nn.^(-2),'r--','LineWidth',linewidth);
  plot(nn,nn.^(-1),'m:','LineWidth',linewidth);
  %
  set(a2,'XScale','log','YScale','log','TickDir','out','Box','on');
  xlabel('n');
  ylabel('relative error');
  title(sprintf('grid-type: %s, a=%g',grid_type,a));
  legend('max-error','rms-error','n^-^2 (for reference)','n^-^1 (for reference)');
  %
  % plot the convergence of the error with "max(dx)":
  f3=figure;a3=axes; hold on;
  plot(dx_max,max_err_rel,'ko-','MarkerSize',markersize,'LineWidth',linewidth);
  plot(dx_max,rms_err_rel,'bo-','MarkerSize',markersize,'LineWidth',linewidth);
  %
  plot(dx_max,dx_max.^(+2),'r--','LineWidth',linewidth);
  plot(dx_max,dx_max.^(+1),'m:','LineWidth',linewidth);
  %
  set(a3,'XScale','log','YScale','log','TickDir','out','Box','on');
  xlabel('max(dx)');
  ylabel('relative error');
  title(sprintf('grid-type: %s, a=%g',grid_type,a));
  legend('max-error','rms-error','dx^2 (for reference)','dx^1 (for reference)');
  %
  iprint=0;
  if iprint==1
    figure(f2);
    print -depsc fd_non-uni_conv_n.eps
    figure(f3);
    print -depsc fd_non-uni_conv_dx.eps
  end
end
%----------------------------------------------------------------
