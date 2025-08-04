clear all; % clears all variables from the matlab workspace
%------------------------------------------------------------------%
% COMMENT
%
% consider a one-dimensional, 2nd-order ODE 
%
% u_{,xx}=-pi^2*sin(pi*x) with: x=[0,1]
%
% with boundary conditions:   u(0)=u(1)=0
%
% -> exact solution: u(x)=sin(pi*x)
%
% using 2nd order finite-differences.
% discretization leads to a linear system in matrix-vector
% form: 
%
%   a*un=b   -> to be solved for "un"
%
% where the matrix "a" is 3-diagonal.
%
% here: we use either a direct solution (thomas algorithm)
% or jacobi/gauss-seidel iteration.
%
%------------------------------------------------------------------%
% USER OPTIONS
%
% debug option: [if set to '1' plots solution at each iteration]
idebug=1;
%
% choose the method used for solving the linear system of equations:
solver_method='thomas';
%solver_method='jacobi';
%solver_method='gauss-seidel';
%
% options (for the iterative methods only)
nitmax=500;  %<-maximum number of iterations
tol=1.e-3;   %<-relative error tolerance for stopping iteration
%
%number of grid points in x:
nx=8000;
%
%-------------------------------------------------------------------%
% CODE
%
%the nodes of the uniform grid:
x=((1:nx)-1)/(nx-1);
%
%the grid width:
dx=x(2)-x(1);
%
%define the variable vector & rhs vector, set to zero:
u=zeros(nx,1);
r=zeros(nx,1);
%
%define the coefficient matrix, in "band-matrix storage format":
% -> store the diagonal in vector "b", the lower diagonal in "a",
%    upper diag in "c":
a=zeros(nx,1);
b=zeros(nx,1);
c=zeros(nx,1);
%
%set up the system matrix & r.h.s. vector:
% [u(i-1)+u(i+1)-2*u(i)]/(dx^2)=-pi*sin(pi*x)
% --> this stencil is evaluated at internal points only
coeff1=-2/dx^2;
coeff2=1/dx^2;
for i=2:nx-1   %[loop excludes the boundary points]
  % the diagonal coefficient (i.e. the one in front of "u(xi)"):
  b(i)=coeff1;
  %
  %the coefficient of "u(xi+1)":
  c(i)=coeff2;
  %
  %the coefficient of "u(xi-1)":
  a(i)=coeff2;
  %
  %the right-hand-side vector entry:
  r(i)=-pi^2*sin(pi*x(i));
end
%now consider the boundary points:
i=1; %left boundary
a(i)=0;
b(i)=1;
c(i)=0;
r(i)=0;
%
i=nx; %right boundary
a(i)=0;
b(i)=1;
c(i)=0;
r(i)=0;
%
%solve the linear algebraic system "a*uu=b", using the method given by
% the variable "solver_method":
t1=tic;
if strcmp(solver_method,'thomas')
  [uu]=solve_linsys_3diag_thomas(a,b,c,r);
elseif strcmp(solver_method,'jacobi') | ...
      strcmp(solver_method,'gauss-seidel') 
  if idebug==1
    f1=figure;a1=axes;
  end
  [uu]=solve_linsys_3diag_iterative(a,b,c,r,solver_method,tol,nitmax,...
                                    idebug,f1,a1);
else
  disp(sprintf('solver method %s not known!'))
  error('laplace1d_solver_method_unknown',...
        sprintf('solver method %s not known!',solver_method))
end
timing=toc(t1);
%
% assign the analytical solution (for comparison):
uref=sin(pi*x)';
%
% compute the error & print to screen:
err1=max(abs(uu-uref));
err2=sqrt(sum((uu-uref).^2)/(nx));
disp(sprintf('nx=%d, solver-method=%s, error: max=%g, rms=%g',...
             nx,solver_method,err1,err2))
disp(sprintf('execution time [sec]: %g',timing))
%
%------------------------------------------------------------------
%plot the result:
f1=figure;a1=axes;hold on;
plot(x,uref,'k-');
plot(x,uu,'ro');
xlabel('x');ylabel('u');
title(sprintf('1D Poisson equation: %s',solver_method));
legend('exact','numerical');
%
