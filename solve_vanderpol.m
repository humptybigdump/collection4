function [t,x] = solve_vanderpol(p)
%
% Function: solve_vanderpol
%
%  Description:
%          Solves the van der Pol oscillator ODE
%
%  Specials: system equations read
%
%          dx_1 = x(2)/p.L
%          dx_2 = (-x(1)-p.a*x(2)*(x(2)^2-p.b))/p.C
%
%  Function Inputs:
%          Structure p with fiels
%          t           ... time vector
%          L           ... inductance
%          C           ... capacity
%          a           ... parameter a in nonlinear curve a*x(2)(x(2)^2-b)
%          b           ... parameter b in nonlinear curve a*x(2)(x(2)^2-b)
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
fun = inline('[x(2)/p.L;(-x(1)-p.a*x(2)*(x(2)^2-p.b))/p.C]','t','x','p'); 

% ------------------------------------------------------------------
% Solve ODE
[t,x] = ode45(@(t,x)fun(t,x,p),p.t,p.x0);
x = x'; 

