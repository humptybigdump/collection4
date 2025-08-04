% Simulates the mathematical pendulum in one dimension 
% with different numerical methods 

% Pendulum quantities
g = 1;                                % gravitational acceleration
l = 1;                                % rod length

% Integration interval
Tstart  = 0;
Tend    = 4000;
tspan   = [Tstart Tend];

% Plotting
tmin = Tend-50;
tmax = Tend;

h = 0.02;

% Initial conditions
q0 = 1;                             
p0 = 0;                               
y0 = [q0;p0];                        

% Equations of motion
qdot = @(t,p) (p);
pdot = @(t,q) (-(g/l)*sin(q));

% Pendulum as ODE system
pendulum_ode = @(t,y) [qdot(t,y(2)); pdot(t,y(1))];
pendulum_jac = @(t,y) [0 1; -cos(y(1)) 0];
                        
tol_newton = 1e-10;

% Hamiltonian, parameter y is an array (#timepoints x 2)
hamiltonian = @(y) (0.5*y(:,2).^2 - cos(y(:,1)));  

H0 = hamiltonian(y0');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Apply numerical integrators
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

[~ , yexpl, runtime] = ...
    myodesolver('explEuler', pendulum_ode, tspan, y0, h);
fprintf('Runtime of EE    %g s\n', runtime);

[~ , yimpl, runtime] = ...
    myodesolver('implEuler',pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton);
fprintf('Runtime of IE    %g s\n', runtime);

[tvec , ysymp, runtime] = ...
    myodesolver('symplEuler',pendulum_ode, tspan, y0, h, qdot, pdot);
fprintf('Runtime of SE    %g s\n', runtime);

[~ , ympr, runtime] = ...
    myodesolver('implMPR', pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton);
fprintf('Runtime of MPR   %g s\n', runtime);

[~ , ytrap, runtime] = ...
    myodesolver('trapez', pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton);
fprintf('Runtime of TR    %g s\n', runtime);

[~ , ystover, runtime] = ...
    myodesolver('stover', pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton);
fprintf('Runtime of SV    %g s\n', runtime);

[~ , yrunge, runtime] = ...
    myodesolver('runge', pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton);
fprintf('Runtime of Runge %g s\n', runtime);

[~ , ybdf2, runtime] = ...
    myodesolver('bdf2',pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton);
fprintf('Runtime of BDF2  %g s\n', runtime);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  Reference solution
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

tic;
odeopt = odeset('RelTol',1e-10,'AbsTol',1e-10);
[T, yref] = ode45(pendulum_ode, Tstart:h:Tend, y0, odeopt);
runtime = toc;
fprintf('Runtime of ode45 %g s\n', runtime);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Plots 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

lw  = 3;                  % linewidth in figures
fs1 = 14;                 % fontsize labels
fs2 = 16;                 % fontsize title

% Angle plots -------------------------------------------------------------
figure(1);
si = 1;
offset = 3;        % plot every 3rd value

ind1 = find(   T>=3950,1);
ind2 = find(tvec>=3950,1);

subplot(2,4,si); si = si+1;
    plot(T(ind1:offset:end),yref(ind1:offset:end,1),'-b', 'LineWidth',lw); 
    hold on;
    plot(tvec(ind2:offset:end),yexpl(ind2:offset:end,1),':r', 'LineWidth',lw); 
    title('Explicit Euler','Fontsize',fs2);
    legend('reference', 'approximation', 'Location', 'Best');
    axis([tmin tmax -Inf Inf]);
    hold off;
    
subplot(2,4,si); si = si+1;
    plot(T(ind1:offset:end),yref(ind1:offset:end,1),'-b', 'LineWidth',lw); 
    hold on;
    plot(tvec(ind2:offset:end),yimpl(ind2:offset:end,1),':r', 'LineWidth',lw); 
    title('Implicit Euler','Fontsize',fs2);
    axis([tmin tmax -Inf Inf]);
    hold off;
    
subplot(2,4,si); si = si+1;
    plot(T(ind1:offset:end),yref(ind1:offset:end,1),'-b', 'LineWidth',lw); 
    hold on;
    plot(tvec(ind2:offset:end),ysymp(ind2:offset:end,1),':r', 'LineWidth',lw); 
    title('Symplectic Euler','Fontsize',fs2);
    axis([tmin tmax -Inf Inf]);
    hold off;
    
subplot(2,4,si); si = si+1;
    plot(T(ind1:offset:end),yref(ind1:offset:end,1),'-b', 'LineWidth',lw); 
    hold on;
    plot(tvec(ind2:offset:end),ympr(ind2:offset:end,1),':r', 'LineWidth',lw); 
    title('Midpoint rule','Fontsize',fs2);
    axis([tmin tmax -Inf Inf]);
    hold off;

subplot(2,4,si); si = si+1;
    plot(T(ind1:offset:end),yref(ind1:offset:end,1),'-b', 'LineWidth',lw); 
    hold on;
    plot(tvec(ind2:offset:end),ytrap(ind2:offset:end,1),':r', 'LineWidth',lw); 
    title('Trapezoidal rule','Fontsize',fs2);
    axis([tmin tmax -Inf Inf]);
    hold off;
    
subplot(2,4,si); si = si+1;
    plot(T(ind1:offset:end),yref(ind1:offset:end,1),'-b', 'LineWidth',lw); 
    hold on;
    plot(tvec(ind2:offset:end),ystover(ind2:offset:end,1),':r', 'LineWidth',lw); 
    title('Stoermer-Verlet','Fontsize',fs2);
    axis([tmin tmax -Inf Inf]);
    hold off;
    
subplot(2,4,si); si = si+1;
    plot(T(ind1:offset:end),yref(ind1:offset:end,1),'-b', 'LineWidth',lw); 
    hold on;
    plot(tvec(ind2:offset:end),yrunge(ind2:offset:end,1),':r', 'LineWidth',lw); 
    title('Runge method','Fontsize',fs2);
    axis([tmin tmax -Inf Inf]);
    hold off;
    
subplot(2,4,si); 
    plot(T(ind1:offset:end),yref(ind1:offset:end,1),'-b', 'LineWidth',lw); 
    hold on;
    plot(tvec(ind2:offset:end),ybdf2(ind2:offset:end,1),':r', 'LineWidth',lw); 
    title('BDF2','Fontsize',fs2);
    axis([tmin tmax -Inf Inf]);
    hold off;

% Energy conservation plots -----------------------------------------------
offset   = 200;         % plot every 200th value

figure(2);
    si = 1;
    subplot(3,3,si); si = si+1;
    plot(tvec(1:offset:end),hamiltonian(yexpl(1:offset:end,:))-H0,'b-', 'LineWidth',lw);
    title('Explicit Euler','Fontsize',fs2) 
    legend('H(p(t),q(t)) - H(p0,q0)', 'Location', 'Best');

    subplot(3,3,si); si = si+1;
    plot(tvec(1:offset:end),hamiltonian(yimpl(1:offset:end,:))-H0,'b-', 'LineWidth',lw);
    title('Implicit Euler','Fontsize',fs2) 

    subplot(3,3,si); si = si+1;
    plot(tvec(1:offset:end),hamiltonian(ysymp(1:offset:end,:))-H0,'b-', 'LineWidth',lw);
    title('Symplectic Euler','Fontsize',fs2) 

    subplot(3,3,si); si = si+1;
    plot(tvec(1:offset:end),hamiltonian(ympr(1:offset:end,:))-H0,'b-', 'LineWidth',lw);
    title('Midpoint rule ','Fontsize',fs2) 

    subplot(3,3,si); si = si+1;
    plot(tvec(1:offset:end),hamiltonian(ytrap(1:offset:end,:))-H0,'b-', 'LineWidth',lw);
    title('Trapezoidal rule','Fontsize',fs2) 
    
    subplot(3,3,si); si = si+1;
    plot(tvec(1:offset:end),hamiltonian(ystover(1:offset:end,:))-H0,'b-', 'LineWidth',lw);
    title('Stoermer-Verlet','Fontsize',fs2);
    
    subplot(3,3,si); si = si+1;
    plot(tvec(1:offset:end),hamiltonian(yrunge(1:offset:end,:))-H0,'b-', 'LineWidth',lw);
    title('Runge method','Fontsize',fs2);
    
    subplot(3,3,si); si = si+1;
    plot(tvec(1:offset:end),hamiltonian(ybdf2(1:offset:end,:))-H0,'b-', 'LineWidth',lw);
    title('BDF2','Fontsize',fs2);

    subplot(3,3,si); 
    plot(T(1:offset:end),hamiltonian(yref(1:offset:end,:))-H0,'b-', 'LineWidth',lw);
    title('dopri5 ','Fontsize',fs2)
