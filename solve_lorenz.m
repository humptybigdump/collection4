function [t,x] = solve_lorenz(p)
%
% Function: solve_vanderpol
%
%  Description:
%          Solves the Lorenz ODE
%
%  Specials: system equations read
%
%          dx = sigma * (y - x)
%          dy = x * (rho - z) - y
%          dz = x * y - beta * z
%
%  Function Inputs:
%          Structure p with fiels
%          t           ... time vector
%          sigma       ... parameter
%          rho         ... parameter
%          beta        ... parameter
%          x0          ... initial state
%
%  Function Outputs:
%          t           ... time vector
%          x           ... numerical solution
%  
%  Authors: Thomas Meurer (KIT)
%  Email: thomas.meurer@kit.edu
%  Website: https://www.mvm.kit.edu/dpe.php
%  Creation date: 28.01.2024
%  Last revision date: 12.12.2024
%  Last revision author: Thomas Meurer (KIT)
%
%  Copyright (c) 2024, DPE/MVM, KIT
%  All rights reserved.

% ------------------------------------------------------------------
%Set system ODE
fun = inline('[p.sigma*(x(2)-x(1));x(1)*(p.rho-x(3))-x(2);x(1)*x(2)-p.beta*x(3)]','t','x','p'); 

% ------------------------------------------------------------------
% Solve ODE
[t,x] = ode45(@(t,x)fun(t,x,p),p.t,p.x0);
x = x'; 

