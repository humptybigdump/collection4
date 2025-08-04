function [SOL,iflag]=sekanten(f,xa,xb,maxiter,tolx,tolf,varargin) 
% function [SOL,iflag]=sekanten(f,xa,xb,maxiter,tolx,tolf,varargin) 
% numerical solution of an equation f(x)=0  
% f must be a handle to a function of at least one variable: f(x,a,b,...) 
% maxiter is a number that specifies the maximum number of iteration steps
% tolx (a real positive number) is the tolerance in the solution x: 
% The iteration will terminate if (x_(n+1)-x_n)/(abs(x_(n+1))+abs(x_n)) <
% tolx.
% SOL is a matrix that monitors the solution progress.  
% You can add additional parameters a,b,... to the function f in
% varargin{:}. 
% EXAMPLE: To find the solution of f(x;c)-x = cos(c*x)-x for c=2: 
% f=@(x,c) cos(c*x)-x;  % define function (Independent variable x, parameter c) 
% xa=0;xb=2; % initial values
% [SOL,iflag]=sekanten(f,xa,xb,50,1e-9,2)

iflag=-2;

% allow default values for maxiter and tolx
if nargin<4 | isempty(maxiter), maxiter=50;end;
if nargin<5 | isempty(tolx), tolx=1e-9;end;
if nargin<6 | isempty(tolf), tolf=1e-9;end;

if tolx <= 1e-15 | tolf <= 1e-15, 
  error('tolx and tolf must be > 1e-15!');
end

% the actual algorithm: secant-algorithm
SOL=zeros(maxiter,6);  % initialize solution array 

for iter=1:maxiter   % do no more than maxiter steps
	fxb=f(xb,varargin{:});
	fxa=f(xa,varargin{:});
	xn = xb - (xb-xa)/(fxb-fxa)*fxb;
  %hold on; plot([xa,xb],[fxa,fxb],'r-');
  %quiver(xn,0,0,f(xn,varargin{:}),1);
  %text([xa,xb]',[fxa,fxb]',num2str([iter;iter+1]),'fonts',18);
	SOL(iter,:)=[xa xn xb fxb fxa abs(xb-xa)];
	if abs(xa-xb)<tolx & abs(f(xn,varargin{:}))<tolf   %/(abs(xa)+abs(xb)) < tolx,
		iflag=0;
		break;  % exit loop if we converged to solution
	end  
	xa = xb; xb = xn;  % update values for next iteration step
end

% if the algorithm has used the maximum number of steps, signal iflag=-1
if iter==maxiter,
	iflag=-1;
end

% return only relevant lines of SOL  
SOL(iter+1:end,:)=[];

