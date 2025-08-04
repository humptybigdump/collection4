function y = runge(odeFun,t,y0,varargin)
%
%  out = runge(odeFun,t,y0,varargin)
%    
%  Computes Runge method approximations
%
% Input arguments:
%
%   odeFun  - handle for y' = f(t,y)
%   t       - time array
%   y0      - initial value 
%
% Output:
%
%   y       - vector with approximations
%
%

nsteps = length(t);

y = zeros(2,nsteps);
y(:,1) = y0;

for k=1:nsteps-1
    tc = t(k+1);
    hc = t(k+1)-t(k);
    y(:,k+1) = y(:,k) + hc * odeFun(tc, y(:,k) + (hc/2)*odeFun(tc,y(:,k)));

end

