function [x,z,t]=solve_pde(p,varargin)
%
% Function: solve_pde
%
%  Description:
%          Solve a (nonlinear) heat equation using the function pdepe
%
%  Specials: model equations read
%
%          PDE:                x_t = d x_zz + c x_z  + f(x,z,t)
%	   Boundary condition: d x_z(0,t) = u(t)
%	                       x_z(1,t) = 0
%          Initial condition:  x(z,0) = 0
%
%            defined on the domain z\in (0,1), t>0.
%
%  Function Inputs:
%          p           ... structure containing model parameters and input function
%          varargin    ... additional optional input, subsequently used to change
%                          the initial condition 
%
%  Function Outputs:
%          x    ... numerical solution
%          z    ... discretized spatial coordinate
%          t    ... discretized time coordinate
%  
%  Authors: Thomas Meurer (KIT)
%  Email: thomas.meurer@kit.edu
%  Website: https://www.mvm.kit.edu/dpe.php
%  Creation date: 15.01.2024
%  Last revision date: 12.12.2024
%  Last revision author: Thomas Meurer (KIT)
%
%  Copyright (c) 2024, DPE/MVM, KIT
%  All rights reserved.

% -------------------------------------------------------------------------------------
% Main function

% Handle input arguments 
if nargin==2 
    p.ic = varargin{1};
end

m = 0;
z = linspace(0.0,1.0,201);
t = p.t; %linspace(0.0,p.t(end),length(p.t));

% Call the PDE solver
opt=odeset('RelTol',1e-4,'AbsTol',1e-7);
sol=pdepe(m,@sys_pde,@sys_ic,@sys_bc,z,t,opt,p);

% Extract the first solution component as u
x = sol(:,:,1);

% -------------------------------------------------------------------------------------
% Subfunctions

function [c,f,s]=sys_pde(z,t,x,DxDz,p)
%
c = 1.0;
f = p.d*DxDz;
s = p.c*DxDz + p.fun(x,DxDz,z,t);

function x0=sys_ic(z,p);
%
if isfield(p,'ic') & ~isempty(p.ic)
    x0 = p.ic(z);  
else
    %Example initial condition
    x0 = sin(pi*z)+cos(pi*z)+sin(3*pi*z)+cos(3*pi*z)+sin(4*pi*z)+cos(4*pi*z);
end

function [pl,ql,pr,qr]=sys_bc(zl,xl,zr,xr,t,p)
%
pl = - interp1(p.t,p.u,t); 
ql = 1.0;
pr = 0.0; 
qr = 1.0;

