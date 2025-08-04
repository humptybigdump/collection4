function [x]=solve_linsys_3diag_iterative(a,b,c,r,method,tol,nitmax,...
                                          idebug,f1,a1)
%
% use: [x]=solve_linsys_3diag_iterative(a,b,c,r,method,tol,nitmax)
%
% solves a linear system M*x=r, where the matrix "M" is
% banded with 3 diagonals, by means of an iterative method:
% either Jacobi's method or Gauss-Seidel
%
% input:
%
% a(1:n)    - lower diagonal coefficients
% b(1:n)    - main  diagonal coefficients
% c(1:n)    - upper diagonal coefficients
% r(1:n)    - r.h.s. vector
% method    - 'jacobi' -> use Jacobi's method
%           - 'gauss-seidel' -> use Gauss-Seidel method
% tol       - scalar tolerance (convergence test)
% nitmax    - maximum number of iterations
%
% output:
%
% x(1:n)    - solution vector
%
n=length(r);  %<- vector length
x=zeros(n,1); %<-pre-define the vector (initialize to zero) => faster
%
iter=0;  % <-iteration counter
%
while iter<=nitmax
  if strcmp(method,'jacobi')
    [x,residual,increment]=iterate_jacobi(x,a,b,c,r);
  elseif strcmp(method,'gauss-seidel')
    [x,residual,increment]=iterate_gauss_seidel(x,a,b,c,r);
  end
  disp(sprintf('%d %g %g',iter,residual,increment))
  if idebug==1
    figure(f1);
    plot(x);set(a1,'YLim',[-.1 1.1]);
    pause(.1);
  end
  if residual<=tol & increment<=tol
    disp(sprintf('linear solver converged after %d iterations',iter))
    disp(sprintf('linear solver error: residual=%g, increment=%g',...
                 residual,increment))
    return
  end
  iter=iter+1;
end
%
error('iterative solution did not converge in %d iterations.',nitmax)
