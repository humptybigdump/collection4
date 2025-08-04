function x = solve_linsys(t,x0,A,varargin)
%
% Function: solve_linsys
%
%  Description:
%          Solve a linear discrete time system 
%
%  Specials: system equations read
%
%          x(k+1) = A*x(k)+f(k), k>=0
%          x(0) = z0
%
%  Function Inputs:
%          t           ... time vector assumed uniformly sampled
%          z0          ... initial state
%          A           ... system matrix
%          varargin    ... additional optional input
%                          B = varargin{1} ... input matrix
%                          u = varargin{2} ... input vector
%
%  Function Outputs:
%          x           ... numerical solution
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

% Initialize
x      = zeros(length(x0),length(t));
x(:,1) = x0;

% Handle the input argument
if nargin==5
    Btilde = varargin{1};
    u = varargin{2};
    f = Btilde*u;
elseif nargin==3
    f = zeros(size(ztilde));
else
    error('Mismatch in number of input arguments.')
end

% Main loop over time vector
for j=2:length(t)
    x(:,j)=A*x(:,j-1)+f(:,j-1);
end


