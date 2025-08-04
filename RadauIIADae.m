function [t,y] = RadauIIADae(ode,tspan,IC,options)
  %% Settings
  h = options.h;
  index = options.index;
  opts = optimset('Display','off');
%   options.fmin = 0.5;
%   options.fmax = 1;
%   options.Sh   = 0.8;
%   options.tol  = 1e-3;

  t = tspan(1):h:tspan(2);
  y = zeros(length(IC),length(t));
  zi = zeros(length(IC),1);
  y(:,1) = IC;
  M = Mass(options);

  %% Consistent Initial Conditions
  G  = options.calcG(t,y(:,1),options.par);
  eq_IC = @(x) options.eqDyn(t,y(:,1),G,x,options.par);
  if index == 2
      mu = (G*G.')\(G*y((options.nF+1):(2*options.nF),1));
      y((2*options.nF+options.nZ+1):(2*options.nF+2*options.nZ),1) = mu;
  end
  lambda = fsolve(eq_IC,zeros(options.nZ,1),opts);
  y((2*options.nF+1):(2*options.nF+options.nZ),1) = lambda;

  butcher.c = [1/3;
               1];
  butcher.A = [5/12 -1/12;
               3/4   1/4];
  butcher.b = [3/4;
               1/4];
  butcher.p = 3;
%    butcher.c = 1;
%    butcher.A = 1;
%    butcher.b = 1;

  butcher.d = butcher.A\butcher.b;

  aeq = @(t,y,z) M*z-ode(t,y);

  %% Time loop
  ny = length(y(:,1));
  butcher.nst = length(butcher.b);
  sdZ = size(zi);
  sdZ(1) = butcher.nst*size(zi,1);
  
  for i1=1:(length(t)-1) 
      % Calcule Step
      [y(:,i1+1),zi] = calcStep(t(i1),y(:,i1),zi,h,aeq,butcher,sdZ,ny,opts);
  end
  y = y.';
end

%% Function Calculate Step 
function [yp1,zp1] = calcStep(t0,y0,z0,h,aeq,butcher,sdZ,ny,opts)
 % Calculating the stages
 [dZ,~,extflg] = fsolve(@(dZ) eq_RK(dZ,t0,y0,z0,h,aeq,butcher),zeros(sdZ),opts);
 
 % Calculating the next step
 yp1 = y0;
 zp1 = z0;
 for i2=1:butcher.nst
    %Zi2 = z0+dZ(((i2-1)*ny+1):((i2-1)*ny+ny));
    yp1 = yp1+h*butcher.b(i2)*(z0+dZ(((i2-1)*ny+1):((i2-1)*ny+ny)));
    %zp1 = zp1-butcher.d(i2)*z0+butcher.d(i2)*(z0+dZ(((i2-1)*ny+1):((i2-1)*ny+ny)));
 end
 dZp1 = fsolve(@(dZ) eq_RK(dZ,t0,yp1,z0,h,aeq,butcher),zeros(sdZ),opts);
 zp1 = zp1+dZp1(((i2-1)*ny+1):((i2-1)*ny+ny));
end

%% Nonlinear Equation System
function F = eq_RK(dZ,t0,y0,z0,h,aeq,butcher)
 ny = length(y0);
 for i1=1:butcher.nst
  AZ = zeros(size(dZ(((i1-1)*ny+1):((i1-1)*ny+ny))));
  for i2=1:butcher.nst
    AZ = AZ + butcher.A(i1,i2)*(z0+dZ(((i2-1)*ny+1):((i2-1)*ny+ny)));
  end
  F(((i1-1)*ny+1):((i1-1)*ny+ny),1) = aeq(t0+butcher.c(i1)*h,y0+h*AZ,z0+dZ(((i1-1)*ny+1):((i1-1)*ny+ny))); 
 end
   
end
function M = Mass(options)
 if options.index == 2
    ni=2;
 else
    ni=1;
 end
 M = eye(2*options.nF+ni*options.nZ,2*options.nF+ni*options.nZ);
 for i1=(2*options.nF+1):(2*options.nF+ni*options.nZ)
    M(i1,i1) = 0;
 end
end