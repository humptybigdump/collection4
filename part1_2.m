clear all; close all;
%-----------------------------------------------------
% "numerical fluid mechanics 1", Exercise 3 - part1, problems 1 & 2
%
% finite-difference approximation of a first derivative 
% on a uniform grid
%
%-----------------------------------------------------
% choose either one of the following finite-difference formulas:
sapprox='backward-first-order'; %<-problem 1
%sapprox='central-second-order'; %<-problem 2
%sapprox='central-fourth-order'; %<-just out of curiosity...
%
% domain boundaries: x \in [xa,xe]
xb=0;
xe=1.0;
%
% number of grid points (start value)
n=4;
%
% loop over refinement levels:
for ii=1:9   
  % the current number of grid points:
  n=n*2;
  nn(ii)=n;     
  %
  % the vector of grid node locations:
  x=xb+(xe-xb)*(0:n-1)/(n-1);
  %
  % an analytical function u(x):
  u=sin(pi*x).*exp(-x/2);
  %
  % the exact derivative (avaluated at points "x"):
  du_ref=pi*cos(pi*x).*exp(-x/2)-sin(pi*x).*exp(-x/2)/2;
  %
  % the (uniform) grid width:
  dx=x(2)-x(1);
  dx_vec(ii)=dx;   
  %
  % the coefficients of the finite-difference approximation 
  % in the interior of the domain:
  if strcmp(sapprox,'backward-first-order')
    % du/dx(x=x(i))=a1*u(x(i-1))+a2*u(x(i))+a3*u(x(i+1))+error
    a1=-1/(dx);
    a2=1/(dx);
    a3=0;
  elseif strcmp(sapprox,'central-second-order')
    % du/dx(x=x(i))=a1*u(x(i-1))+a2*u(x(i))+a3*u(x(i+1))+error
    a1=-1/(2*dx);
    a2=0;
    a3=1/(2*dx);
  elseif strcmp(sapprox,'central-fourth-order')
    % du/dx(x=x(i))=a4*u(x(i-2))+a1*u(x(i-1))+a2*u(x(i))
    %              +a3*u(x(i+1))+a5*u(x(i+2))+error
    a4=+1/(12*dx);
    a1=-8/(12*dx);
    a2=0;
    a3=+8/(12*dx);
    a5=-1/(12*dx);
  end
  %
  % create vectors with coefficient values
  % (corresponding to first lower, main, first upper diagonal, respectively)
  va1=ones(n-1,1)*a1;
  va2=ones(n,1  )*a2;
  va3=ones(n-1,1)*a3;
  if strcmp(sapprox,'central-fourth-order')
    va4=ones(n-2,1)*a4;
    va5=ones(n-2,1)*a5;
  end
  %
  % assign the matrix "D" which when applied to the vector of function 
  % values "u(x)" yields the approximation of the derivative, i.e.
  % A.u = du
  %
  % note on matlab fct. "diag": "diag(v,k)" creates matrix with vector "v" on 
  % k-th diagonal (k=0 being the main diagonal)
  % remember: the size of the matrix created is "n+abs(k)" 
  A=diag(va2,0);
  A=A+diag(va1,-1);
  A=A+diag(va3,+1);
  if strcmp(sapprox,'central-fourth-order')
    A=A+diag(va4,-2);
    A=A+diag(va5,+2);
  end
  %
  % modify the matrix "A" for the specific finite-difference
  % approximations at the boundary points: 
  if strcmp(sapprox,'backward-first-order')
    % in this case the interior scheme is of 1st order, 
    % i.e. it is okay to simply apply the opposite 
    % bias, i.e. forward differencing:
    % -> du/dx(x=x(i))=b2*u(x(i))  +b3*u(x(i+1))+error  for i=1
    % (note that for i=n the "interior" formula works)
    A(1,:)=zeros(size(A(1,:))); %first blank out the first line of "A"
    A(1,1)=-1/(dx);
    A(1,2)=+1/(dx);
  elseif strcmp(sapprox,'central-second-order')
    % du/dx(x=x(i))=b1*u(x(i))+b2*u(x(i+1))+b3*u(x(i+2))+error  for i=1
    % with: b1=-3/(2*dx), b2=4/(2*dx), b3=-1/(2*dx)
    % du/dx(x=x(i))=c1*u(x(i-2))+c2*u(x(i-1))+c3*u(x(i))+error  for i=n
    % with: c1=1/(2*dx), c2=-4/(2*dx), c3=3/(2*dx)
    A(1,:)=zeros(size(A(1,:))); %first blank out the first line of "A"
    A(1,1)=-3/(2*dx);
    A(1,2)=4/(2*dx);
    A(1,3)=-1/(2*dx);
    A(end,:)=zeros(size(A(end,:))); % blank out the last line of "A"
    A(end,end-2)=1/(2*dx);
    A(end,end-1)=-4/(2*dx);
    A(end,end)=3/(2*dx);
  elseif strcmp(sapprox,'central-fourth-order')
    % du/dx(x=x(i))=a1*u(x(i))+a2*u(x(i+1))+a3*u(x(i+2))
    %              +a4*u(x(i+3))+a5*u(x(i+4))+error          for i=1
    % with: a1=-25/(12*dx), a2=4/dx, a3=-3/dx, a4=4/(3*dx), a5=-1/(4*dx)
    % at i=n: the formula's order is inverted and the signs are flipped
    % 
    A(1,:)=zeros(size(A(1,:))); %first blank out the first line of "A"
    A(1,1)=-25/(12*dx);
    A(1,2)=+4/(dx);
    A(1,3)=-3/(dx);
    A(1,4)=+4/(3*dx);
    A(1,5)=-1/(4*dx);
    A(end,:)=zeros(size(A(end,:))); % blank out the last line of "A"
    A(end,end-4)=+1/(4*dx);
    A(end,end-3)=-4/(3*dx);
    A(end,end-2)=+3/(dx);
    A(end,end-1)=-4/(dx);
    A(end,end  )=+25/(12*dx);
    %
    % we also need to correct the first interior points (i=2 & i=n-1):
    % du/dx(x=x(i))=a1*u(x(i-1))+a2*u(x(i))+a3*u(x(i+1))
    %              +a4*u(x(i+2))+a5*u(x(i+3))+error          for i=1
    % with: a1=-1/(4*dx), a2=-5/(6*dx), a3=3/(2*dx), a4=-1/(2*dx), a5=1/(12*dx)
    % at i=n-1: the formula's order is inverted and the signs are flipped
    A(2,:)=zeros(size(A(2,:))); %first blank out the 2nd line of "A"
    A(2,1)=-1/(4*dx);
    A(2,2)=-5/(6*dx);
    A(2,3)=+3/(2*dx);
    A(2,4)=-1/(2*dx);
    A(2,5)=+1/(12*dx);
    A(end-1,:)=zeros(size(A(end-1,:))); % blank out the last line of "A"
    A(end-1,end-4)=-1/(12*dx);
    A(end-1,end-3)=+1/(2*dx);
    A(end-1,end-2)=-3/(2*dx);
    A(end-1,end-1)=+5/(6*dx);
    A(end-1,end  )=+1/(4*dx);
  end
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
  max_err=max(abs(err));
  rms_err=sqrt(mean(err.^2));
  %
  % normalize the errors with the max-abs of the reference value:
  norm=max(abs(du_ref));
  max_err_rel(ii)=max_err/norm; 
  rms_err_rel(ii)=rms_err/norm; 
  %
  % output to screen:
  disp(sprintf('N dx max-err rms-err\n %d %g %g %g',...
               n,dx,max_err_rel(ii),rms_err_rel(ii)));%
  %
  % plot approx. vs. reference solution
  % (seeing is believing):
  f=figure;a=axes; hold on;
  plot(x,du_ref,'ko');
  plot(x,du,'rx');
  pause(1);
  %
end   
% after looping over refinement:
%
% plot the convergence of the error with "n":
f2=figure;a2=axes; hold on;
plot(nn,max_err_rel,'ko-');
plot(nn,rms_err_rel,'bo-');
%
plot(nn,nn.^(-2),'r--');
plot(nn,nn.^(-1),'m--');
if strcmp(sapprox,'central-fourth-order')
  plot(nn,nn.^(-4),'c--');
end
%
set(a2,'XScale','log','YScale','log');
xlabel('n');
ylabel('relative error');
title(sprintf('first derivative computation, scheme: %s',sapprox));
legend('max-error','rms-error','n^-^2 (for reference)','n^-^1 (for reference)');
if strcmp(sapprox,'central-fourth-order')
  legend('max-error','rms-error','n^-^2 (for reference)',...
         'n^-^1 (for reference)','n^-^4 (for reference)');
end
%
% plot the convergence of the error with "dx":
f2b=figure;a2b=axes; hold on;
plot(dx_vec,max_err_rel,'ko-');
plot(dx_vec,rms_err_rel,'bo-');
%
plot(dx_vec,dx_vec.^(2),'r--');
plot(dx_vec,dx_vec.^(1),'m--');
if strcmp(sapprox,'central-fourth-order')
  plot(dx_vec,dx_vec.^(4),'c--');
end
%
set(a2b,'XScale','log','YScale','log');
xlabel('\Delta x');
ylabel('relative error');
title(sprintf('first derivative computation, scheme: %s',sapprox));
legend('max-error','rms-error','\Delta x^2 (for reference)','\Delta x^1 (for reference)');
if strcmp(sapprox,'central-fourth-order')
  legend('max-error','rms-error','\Delta x^2 (for reference)',...
         '\Delta x^1 (for reference)','\Delta x^4 (for reference)');
end
%
