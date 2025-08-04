function xdot = sonnleitner_ode(t,x,p,u)
%
% Function: sonnleitner_ode
%
%  Description:
%          Defines right hand side of Sonnleitner's bottleneck model
%          for yeast fermentation
%
%  Specials: model equations are given by four differential equations in the states
%          x(1) ... biomass B
%          x(2) ... substrate S concentration
%          x(3) ... ethanol E concentration
%          x(4) ... oxygen O2 concentration
%
%  Function Inputs:
%          t    ... time vector
%          x    ... state vector
%          p    ... structure containing model parameters
%          u    ... structure containing input function and corresponding time vector
%
%  Function Outputs:
%          xdot ... right hand side of model equations
%
%  Authors: Thomas Meurer (KIT)
%  Email: thomas.meurer@kit.edu
%  Website: https://www.mvm.kit.edu/dpe.php
%  Creation date: 20.01.2025
%  Last revision date: 20.01.2025
%  Last revision author: Thomas Meurer (KIT)
%
%  Copyright (c) 2025, DPE/MVM, KIT
%  All rights reserved.

%Assignments for improved readablity
B  = x(1);
S  = x(2);
E  = x(3); 
O2 = x(4); 

%Sonnleitner model
rs = p.ks*S/(S+p.Ks);
re = p.ke*E/(E+p.Ke);
ro = p.ko*O2/(O2+p.Ko)*(p.Ki/(p.Ki+E));

r1 = min([rs,ro/p.a1]);
r2 = max([0,rs-ro/p.a1]);
r3 = max([0,min([re,(ro-p.a1*rs)/p.a3])]);

%Dilution rate
D = interp1(u.t,u.u,t); 

%Balance equations
Bdot = -D*B+(p.b1*r1+p.b2*r2+p.b3*r3)*B;
Sdot = D*(p.Sin-S)-(r1+r2)*B;
Edot = D*(p.Ein-E)+(p.d2*r2-r3)*B;
O2dot = D*(p.O2in-O2)+p.kla*(p.O2star-O2)-(p.a1*r1+p.a3*r3)*B; 

xdot = [Bdot;Sdot;Edot;O2dot]; 

