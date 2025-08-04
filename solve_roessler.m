function [t,x] = solve_roessler(p)
%
% Function: solve_vanderpol
%
%  Description:
%          Solves the Roessler ODE
%
%  Specials: system equations read
%
%          dx = - (y + z)
%          dy = x + a*y
%          dz = b+x*z - c*z
%
%  Function Inputs:
%          Structure p with fiels
%          t           ... time vector
%          a           ... parameter
%          b           ... parameter
%          c           ... parameter
%          x0          ... initial state
%
%  Function Outputs:
%          t           ... time vector
%          x           ... numerical solution
%  
%  Authors: Thomas Meurer (KIT)
%  Email: thomas.meurer@kit.edu
%  Website: https://www.mvm.kit.edu/dpe.php
%  Creation date: 10.02.2025
%  Last revision date: 10.02.2025
%  Last revision author: Thomas Meurer (KIT)
%
%  Copyright (c) 2025, DPE/MVM, KIT
%  All rights reserved.

% ------------------------------------------------------------------
%Set system ODE
fun = inline('[-(x(2)+x(3));x(1)+p.a*x(2);p.b+x(1)*x(3)-p.c*x(3)]','t','x','p'); 

% ------------------------------------------------------------------
% Solve ODE
[t,x] = ode45(@(t,x)fun(t,x,p),p.t,p.x0);
x = x'; 

