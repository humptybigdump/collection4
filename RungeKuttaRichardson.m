function sol = RungeKuttaRichardson(ode,tspan,IC,options)
  % Initialization
  sol = struct();
  h = options.h;
  p = options.p;
  sol.x = tspan(1);
  sol.y = zeros(length(IC),1);
  sol.y(:,1) = IC;

  % Butcher Tableau
  c = [0 0.5 0.5 1];
  a = [0   0   0   0;
       0.5 0   0   0;
       0   0.5 0   0;
       0   0   1   0];
  b = [1/6 1/3 1/3 1/6];

  % Time loop
  i1 = 1;
  hnew = h;
  sol.n_rej = 0;
  sol.n_acc = 0;
  while true
      h  = hnew;  

      % Calculating the intermediate step
      % Calculating the stages
      k  = zeros(length(b),length(IC));
      for i2=1:length(b)
        k(i2,:)  = ode(sol.x(i1)+c(i2)*h,sol.y(:,i1)+h*(a(i2,:)*k).').';
      end
      y1 = sol.y(:,i1) + h*(b*k).';

      % Calculating the actual step once subsequently (y2), once direct (w)
      % Calculating the stages
      k  = zeros(length(b),length(IC));
      k2 = zeros(length(b),length(IC));
      for i2=1:length(b)
        k(i2,:)  = ode(sol.x(i1)+h+c(i2)*h,y1+h*(a(i2,:)*k).').';
        k2(i2,:) = ode(sol.x(i1)+c(i2)*2*h,sol.y(:,i1)+2*h*(a(i2,:)*k2).').';
      end
      y2 = y1 + h*(b*k).';
      w  = sol.y(:,i1) + 2*h*(b*k2).';

      % Calculating the error
      tau = 1/(2^p-1)*norm(y2-w)/norm(y2);

      % Calculate the new time step width:
      hnew = h*min(options.fmax,max(options.fmin,options.Sh*(options.tol/tau)^(1/(p+1))));

      if tau<options.tol
        sol.n_acc = sol.n_acc+1;
        sol.x(i1+1) = sol.x(i1)+2*h;
        sol.y(:,i1+1) = y2 + (y2-w)/(2^p-1);
        i1 = i1+1;
        if sol.x(i1) > tspan(2)
          sol.y(:,i1) = interp1(sol.x,sol.y.',tspan(2)).';
          sol.x(i1) = tspan(2);
          break
        end
      else
        sol.n_rej = sol.n_rej+1;
      end
      


      
  end
end