function [x]=solve_linsys_3diag_thomas(a,b,c,r)
%
% use: [x]=solve_linsys_3diag_thomas(a,b,c,r)
%
% solves a linear system M*x=r, where the matrix "M" is
% banded with 3 diagonals, by means of Thomas' algorithm
% (particular form of Gauss elimination)
%
% input:
%
% a(1:n)    - lower diagonal coefficients
% b(1:n)    - main  diagonal coefficients
% c(1:n)    - upper diagonal coefficients
% r(1:n)    - r.h.s. vector
%
% output:
%
% x(1:n)    - solution vector
%
n=length(r);
x=zeros(n,1);
%
% (1) forward elimination phase:
for i=2:n
  b(i)=b(i)-a(i)*c(i-1)/b(i-1);
  r(i)=r(i)-r(i-1)*a(i)/b(i-1);
end
%
% (2) backward substitution phase:
x(n)=r(n)/b(n);
for i=n-1:-1:1
  x(i)=(r(i)-x(i+1)*c(i))/b(i);
end
