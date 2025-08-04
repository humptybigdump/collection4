%% Parameters
tf = 2; % final time
m = 1; % mass
x0 = [0; 0]; % initial state
x1f = 4; % x_1(tf) = x_{1f}
dt = 0.1; % sample time of solution
N = tf/dt;
tu = linspace(0,tf-dt,N);

%% iniital guess 
w0 = zeros(1,N);

%% fmincon call
uOpt = fmincon(@(w_)mayerCost(w_,x0,tf,m),... % cost
               w0,... % u0,u1,...,uN-1      N in total
               [],[],...
               [],[],...
               [],[],...
               @(w_)constraints(w_,x0,x1f,tf,m));

% simulate again using ode45 with optimal input
tu = linspace(0,tf-dt,N);
[tOde,xOpt] = ode45(@(t_,x_)pointMassRightHandSideFun(t_,x_,struct('time',tu,'data',uOpt),m),0:1e-2:tf,x0);
xOpt = xOpt.';
               
%% Plot the solution
figure
subplot(3,1,1)
plot(tOde,xOpt(1,:), 'LineWidth', 2)
grid on
ylabel('x_1')
subplot(3,1,2)
plot(tOde,xOpt(2,:), 'LineWidth', 2)
grid on
ylabel('x_2')
subplot(3,1,3)
stairs([tu,tf],[uOpt(:);uOpt(end)], 'LineWidth', 2)
grid on
ylabel('u^*')
xlabel('Time in s')

%% Local functions
function cost_ = mayerCost(w_,x0_,tf_,m_)
    % A function that evaluates the Mayer cost.
    % inputs: w_ ... input vector [u_0,u_1,...,u_{N-1}], 
    % output: cost_ ... Mayer cost of the extended system
    %
end

function [ineqs_,eqs_] = constraints(w_,x0_,x1f_,tf_,m_)
    % A function that evaluates the constraints.
    % inputs: w_ ... input vector [u_0,u_1,...,u_{N-1}], 
    % output: ineqs_ ... inequality constraints
    %         eqs_ ... equality constraints
    %
end

end

function dzdt_ = extendedDynamicsRightHandSideFun(t_,z_,u_,m_)
    % A function that evaluates the right-hand-side of the extended system.
    % inputs: t_ ... time
    %         z_ ... state vector [x_1,x_2,q].', position, velocity, running cost integrand 
    %         u_ ... control force as scalar or struct with fields "time" and "data"
    %         m_ ... mass of the point
    % output: dzdt_ ... time derivative of extended state vector
    %
end

function dxdt_ = pointMassRightHandSideFun(t_,x_,u_,m_)
    % A function that evaluates the right-hand-side of the point mass system.
    % inputs: t_ ... time
    %         x_ ... state vector [x_1,x_2], position, velocity
    %         u_ ... control force as scalar or struct with fields "time" and "data"
    %         m_ ... mass of the point
    % output: dxdt_ ... time derivative of state vector
    %
    if isstruct(u_)
        u = interp1(u_.time,u_.data.',t_,'previous','extrap').';
    else
        u = u_;
    end
    A = [0 1;
         0 0];
    b = [0;1/m_];
    dxdt_ = A*x_ + b*u;
end
