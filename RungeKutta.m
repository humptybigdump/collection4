function sol = RungeKutta(ode,tspan,IC,options)
  % Initialization
  sol = struct();
  h = options.h;
  sol.x = tspan(1):h:tspan(2);
  sol.x(end) = tspan(2);
  sol.y = zeros(length(IC),length(sol.x));
  sol.y(:,1) = IC;

  % Butcher Tableau
  c = [0 0.5 0.5 1];
  a = [0   0   0   0;
       0.5 0   0   0;
       0   0.5 0   0;
       0   0   1   0];
  b = [1/6 1/3 1/3 1/6];

  % Time loop
  for i1=1:(length(sol.x)-1)
      h=sol.x(i1+1)-sol.x(i1);
      % Calculating the stages
      k = zeros(length(b),length(IC));
      for i2=1:length(b)
        k(i2,:) = ode(sol.x(i1)+c(i2)*h,sol.y(:,i1)+h*(a(i2,:)*k).').';
      end
      % Calculating the next step
      sol.y(:,i1+1) = sol.y(:,i1) + h*(b*k).';
  end
end