function [maxnorm_residual,maxnorm_increment]=norms(x,xold,a,b,c,r)
%
% use: [maxnorm_residual,maxnorm_increment]=norms(x,xold,a,b,c,r)
%
%
n=length(r);
%
% compute the maximum-norm of the increment max|x-xtmp|/max|x|:
maxnorm_increment=max(abs(x-xold))/max(abs(x));
%
% compute the maximum norm of the residual: M*x=r -> max|M*x-r|
maxnorm_residual=max(abs(matrix_vector_prod_3diag(a,b,c,x)-r));
%
%normalize this norm by the norm of the r.h.s. vector itself:
maxnorm_residual=maxnorm_residual/max(abs(r));
%
%----------------------------------------------------------------
function [resvec]=matrix_vector_prod_3diag(a,b,c,x)
%
% use: [resvec]=matrix_vector_prod_3diag(a,b,c,x)
%
% computes the product between a banded 3-diag matrix and a 
% vector: M*x
%
% input:
%
% a(1:n)    - lower diagonal coefficients of matrix "M"
% b(1:n)    - main  diagonal coefficients of matrix "M"
% c(1:n)    - upper diagonal coefficients of matrix "M"
% x(1:n)    - vector "x"
%
% output:
%
% resvec(1:n) - the product vector M*x
%
n=length(x);
resvec=zeros(n,1); 
%
% lower end:
i=1;
resvec(i)=b(i)*x(i)+c(i)*x(i+1);
%
% central points:
for i=2:n-1
  resvec(i)=a(i)*x(i-1)+b(i)*x(i)+c(i)*x(i+1);
end
%
% upper end:
i=n;
resvec(i)=a(i)*x(i-1)+b(i)*x(i);
%