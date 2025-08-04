classdef simulation
    properties
        name
        type
        solver = @ode45
        tspan
        fval
        dt
        frames
        pres_kin
        axis = [-1 1 -1 1 -1 1];
    end
    methods
        function resultobj = run(simobj,modelobj)
            resultobj      = result();
            resultobj.name = "Result_"+simobj.name+"_"+datestr(now()); 
            sw_interp      = true;
            switch simobj.type
                case "kinematic_ode"
                    IC    = zeros(7*length(modelobj.bodyobj),1);
                    for i1=1:length(modelobj.bodyobj)
                        IC((i1-1)*7+4) = 1;
                    end
                    [t,y] = simobj.solver(@(t,y) simulation.kinematic_ode(t,y,simobj,modelobj),simobj.tspan,IC);
                case "dynamic_ode"
                    nKINEM = 7*length(modelobj.bodyobj);
                    nKINET = 6*length(modelobj.bodyobj);
                    IC    = zeros(nKINEM+nKINET,1); 
                    for i1=1:length(modelobj.bodyobj)
                        IC((nKINEM+(i1-1)*6+1):(nKINEM+(i1-1)*6+3)) = modelobj.bodyobj(i1).v0;
                        IC((nKINEM+(i1-1)*6+4):(nKINEM+(i1-1)*6+6)) = modelobj.bodyobj(i1).omega0;
                        IC((i1-1)*7+4) = 1;
                    end
                    options = odeset('abstol',1e-4,'RelTol',1e-6);
                    [t,y] = simobj.solver(@(t,y) simulation.dynamic_ode(t,y,simobj,modelobj),simobj.tspan,IC,options);
                case "dynamic_dae"
                case "inverse_kinematics"
                    % Initial displacement
                    x0 = zeros(7*length(modelobj.bodyobj),1);
                    for i1=1:length(modelobj.bodyobj)
                        x0(7*(i1-1)+4)= 1;
                    end
                    % Solving the constraint equations
                    [x,simobj.fval] = simobj.solver(@(x) simulation.gEq(x,modelobj),x0);
                    resultobj.t = [0 1];
                    resultobj.y = [[x0.' zeros(6*length(modelobj.bodyobj),1).']; [x.' zeros(6*length(modelobj.bodyobj),1).']];
                    % Interpolating the solution according to prescribed
                    % time behaviour
                    resultobj = simobj.target_interp1(modelobj,resultobj);
                    sw_interp = false;
                case "inverse_dynamics"
                    % Initial displacement
                    x0 = zeros(7*length(modelobj.bodyobj),1);
                    for i1=1:length(modelobj.bodyobj)
                        x0(7*(i1-1)+4)= 1;
                    end
                    % Solving the constraint equations
                    [x,simobj.fval] = simobj.solver(@(x) simulation.gEq(x,modelobj),x0);
                    % Normalize q in x:
                    for i1=1:length(modelobj.bodyobj)
                       x((7*(i1-1)+4):(7*(i1-1)+7)) = x((7*(i1-1)+4):(7*(i1-1)+7))/norm(x((7*(i1-1)+4):(7*(i1-1)+7))); 
                    end
                    resultobj.t = [0 1];
                    resultobj.y = [[x0.' zeros(6*length(modelobj.bodyobj),1).']; [x.' zeros(6*length(modelobj.bodyobj),1).']];
                    % Interpolating the solution according to prescribed
                    % time behaviour
                    resultobj = simobj.target_interp1(modelobj,resultobj);
                    sw_interp = false;
                    [resultobj.tcheck,resultobj.ycheck] = ode45(@(t,y) simulation.Checkydot(t,y,resultobj),[resultobj.t(1) resultobj.t(end)],resultobj.y(1,:));

            end
            if sw_interp
             resultobj.t = linspace(t(1),t(end),simobj.frames).';
             resultobj.y = interp1(t,y,resultobj.t);
            end
                      
        end
        function resultobj = target_interp1(simobj,modelobj,resultobj)
            t       = linspace(simobj.tspan(1),simobj.tspan(2),simobj.frames).';
            v_target = zeros(size(t));
            a_target = zeros(size(t));
            x_target = zeros(size(t));
            v0       = 1/(t(end)-1/2*(simobj.dt(1)+simobj.dt(2)));

            rng = t<=simobj.dt(1);
            a3  = -2*v0/simobj.dt(1)^3;
            a2  =  3*v0/simobj.dt(1)^2;
            x_target(rng) = -1/2*v0/simobj.dt(1)^3*t(rng).^4+v0/simobj.dt(1)^2*t(rng).^3;
            v_target(rng) = a3*t(rng).^3+a2*t(rng).^2;
            a_target(rng) = 3*a3*t(rng).^2+2*a2*t(rng);

            rng = t>simobj.dt(1) & t<=t(end)-simobj.dt(2);
            x_target(rng) = v0*(t(rng)-simobj.dt(1))+1/2*v0*simobj.dt(1);
            v_target(rng) = v0*ones(size(t(rng)));

            rng = t>t(end)-simobj.dt(2);
            b3  = 2*v0/simobj.dt(2)^3;
            b2  = 3*v0/simobj.dt(2)^2;
            x_target(rng) = 1/2*v0/simobj.dt(2)^3*(t(rng)-t(end)).^4+v0/simobj.dt(2)^2*(t(rng)-t(end)).^3+1;
            v_target(rng) = b3*(t(rng)-t(end)).^3+b2*(t(rng)-t(end)).^2;
            a_target(rng) = 3*b3*(t(rng)-t(end)).^2+2*b2*(t(rng)-t(end));
            
            resultobj.t = t;
            %
            % y = [u;q;v;om_k]; ydot = [v;qdot;a;om_kdot]
            %
            % Number of position coordinates
            nX = 7*length(modelobj.bodyobj);
            % Storing result from inverse kinematics to y_kin and assigning position 
            % coordinates and derivatives (u and q of y and v and qdot of ydot)
            y_kin = resultobj.y; % 2x(7+6)*nBodies
            resultobj.y            = zeros(length(resultobj.t),(7+6)*length(modelobj.bodyobj));
            resultobj.ydot         = zeros(length(resultobj.t),(7+6)*length(modelobj.bodyobj));
            yddot                  = zeros(length(resultobj.t),(7+6)*length(modelobj.bodyobj));
            resultobj.y(:,1:nX)    = y_kin(1,1:nX) + x_target.*(y_kin(2,1:nX)-y_kin(1,1:nX));
            resultobj.ydot(:,1:nX) = v_target.*(y_kin(2,1:nX)-y_kin(1,1:nX));
            yddot(:,1:nX)          = a_target.*(y_kin(2,1:nX)-y_kin(1,1:nX));
            % Correcting q in order to match quaternion constraint:
            for i1=1:length(resultobj.t)
               for i2=1:length(modelobj.bodyobj)
                resultobj.y(i1,(7*(i2-1)+4):(7*(i2-1)+7)) = resultobj.y(i1,(7*(i2-1)+4):(7*(i2-1)+7))/norm(resultobj.y(i1,(7*(i2-1)+4):(7*(i2-1)+7))); 
               end
            end
            % Correcting qdot and qddot in order to match derivatives of quaternion
            % constraint: 2*q.'*qdot = 0 and 2*qdot.'*qdot + 2*q.'*qddot = 0
            for i1=1:length(resultobj.t)
                for i2=1:length(modelobj.bodyobj)
                qdot_square = resultobj.ydot(i1,(7*(i2-1)+4):(7*(i2-1)+7))*resultobj.ydot(i1,(7*(i2-1)+4):(7*(i2-1)+7)).';
                if     abs(resultobj.y(i1,7*(i2-1)+4))>0
                    resultobj.ydot(i1,7*(i2-1)+4) = -(            resultobj.ydot(i1,7*(i2-1)+5)*resultobj.y(i1,7*(i2-1)+5)+resultobj.ydot(i1,7*(i2-1)+6)*resultobj.y(i1,7*(i2-1)+6)+resultobj.ydot(i1,7*(i2-1)+7)*resultobj.y(i1,7*(i2-1)+7))/resultobj.y(i1,7*(i2-1)+4);
                    yddot(i1,7*(i2-1)+4)          = -(qdot_square+         yddot(i1,7*(i2-1)+5)*resultobj.y(i1,7*(i2-1)+5)+         yddot(i1,7*(i2-1)+6)*resultobj.y(i1,7*(i2-1)+6)+         yddot(i1,7*(i2-1)+7)*resultobj.y(i1,7*(i2-1)+7))/resultobj.y(i1,7*(i2-1)+4);
                elseif abs(resultobj.y(i1,7*(i2-1)+5))>0
                    resultobj.ydot(i1,7*(i2-1)+5) = -(            resultobj.ydot(i1,7*(i2-1)+4)*resultobj.y(i1,7*(i2-1)+4)+resultobj.ydot(i1,7*(i2-1)+6)*resultobj.y(i1,7*(i2-1)+6)+resultobj.ydot(i1,7*(i2-1)+7)*resultobj.y(i1,7*(i2-1)+7))/resultobj.y(i1,7*(i2-1)+5);
                    yddot(i1,7*(i2-1)+5)          = -(qdot_square+         yddot(i1,7*(i2-1)+4)*resultobj.y(i1,7*(i2-1)+4)+         yddot(i1,7*(i2-1)+6)*resultobj.y(i1,7*(i2-1)+6)+         yddot(i1,7*(i2-1)+7)*resultobj.y(i1,7*(i2-1)+7))/resultobj.y(i1,7*(i2-1)+5);
                elseif abs(resultobj.y(i1,7*(i2-1)+6))>0
                    resultobj.ydot(i1,7*(i2-1)+6) = -(            resultobj.ydot(i1,7*(i2-1)+4)*resultobj.y(i1,7*(i2-1)+4)+resultobj.ydot(i1,7*(i2-1)+5)*resultobj.y(i1,7*(i2-1)+5)+resultobj.ydot(i1,7*(i2-1)+7)*resultobj.y(i1,7*(i2-1)+7))/resultobj.y(i1,7*(i2-1)+6);
                    yddot(i1,7*(i2-1)+6)          = -(qdot_square+         yddot(i1,7*(i2-1)+4)*resultobj.y(i1,7*(i2-1)+4)+         yddot(i1,7*(i2-1)+5)*resultobj.y(i1,7*(i2-1)+5)+         yddot(i1,7*(i2-1)+7)*resultobj.y(i1,7*(i2-1)+7))/resultobj.y(i1,7*(i2-1)+6);
                elseif abs(resultobj.y(i1,7*(i2-1)+7))>0
                    resultobj.ydot(i1,7*(i2-1)+7) = -(            resultobj.ydot(i1,7*(i2-1)+4)*resultobj.y(i1,7*(i2-1)+4)+resultobj.ydot(i1,7*(i2-1)+5)*resultobj.y(i1,7*(i2-1)+5)+resultobj.ydot(i1,7*(i2-1)+6)*resultobj.y(i1,7*(i2-1)+6))/resultobj.y(i1,7*(i2-1)+7);
                    yddot(i1,7*(i2-1)+7)          = -(qdot_square+         yddot(i1,7*(i2-1)+4)*resultobj.y(i1,7*(i2-1)+4)+         yddot(i1,7*(i2-1)+5)*resultobj.y(i1,7*(i2-1)+5)+         yddot(i1,7*(i2-1)+6)*resultobj.y(i1,7*(i2-1)+6))/resultobj.y(i1,7*(i2-1)+7);
                end
                end
            end
            
            % Assigning v to y for each body and a to ydot for each body
            for i1=1:length(modelobj.bodyobj)
               resultobj.y(:,(nX+6*(i1-1)+1):(nX+6*(i1-1)+3))    = v_target.*(y_kin(2,(7*(i1-1)+1):(7*(i1-1)+3))-y_kin(1,(7*(i1-1)+1):(7*(i1-1)+3)));
               resultobj.ydot(:,(nX+6*(i1-1)+1):(nX+6*(i1-1)+3)) = a_target.*(y_kin(2,(7*(i1-1)+1):(7*(i1-1)+3))-y_kin(1,(7*(i1-1)+1):(7*(i1-1)+3)));
            end
            % Calculating omega_k and omega_kdot for each body and
            % assigning them to y and ydot 
            for i1=1:length(modelobj.bodyobj)
                for i2=1:length(resultobj.t)
                  q0      = resultobj.y(i2,7*(i1-1)+4);
                  qv      = resultobj.y(i2,(7*(i1-1)+5):(7*(i1-1)+7)).';
                  q0dot   = resultobj.ydot(i2,7*(i1-1)+4);
                  qvdot   = resultobj.ydot(i2,(7*(i1-1)+5):(7*(i1-1)+7)).';
                  qvddot  =          yddot(i2,(7*(i1-1)+5):(7*(i1-1)+7)).';
                  Qv      = [0    -qv(3) qv(2);
                            qv(3)  0    -qv(1);
                           -qv(2)  qv(1) 0 ];
                  Qvdot   = [0       -qvdot(3) qvdot(2);
                            qvdot(3)  0       -qvdot(1);
                           -qvdot(2)  qvdot(1) 0 ];
                  A       = 1/2*(   q0*eye(3,3)+Qv);
                  Adot    = 1/2*(q0dot*eye(3,3)+Qvdot);
                  resultobj.y(i2,(nX+6*(i1-1)+4):(nX+6*(i1-1)+6)) = (A\qvdot).';
                  resultobj.ydot(i2,(nX+6*(i1-1)+4):(nX+6*(i1-1)+6)) = (A\(qvddot-Adot*resultobj.y(i2,(nX+6*(i1-1)+4):(nX+6*(i1-1)+6)).')).';
                end
            end


        end
    end
    methods(Static)
        function dy = kinematic_ode(t,y,simobj,modelobj)
            dy = zeros(7*length(modelobj.bodyobj),1);
            
            for i1=1:length(modelobj.bodyobj)
               for i2=1:length(simobj.pres_kin)
                   if i1==simobj.pres_kin(i2).i_body
                      v         = interp1(simobj.pres_kin(i2).t_pres,simobj.pres_kin(i2).v_pres,t).'...
                                  + QuadRotation(interp1(simobj.pres_kin(i2).t_pres,simobj.pres_kin(i2).v_k_pres,t),[y((i1-1)*7+4) y(((i1-1)*7+5):((i1-1)*7+7)).']).';
                      omega_k   = interp1(simobj.pres_kin(i2).t_pres,simobj.pres_kin(i2).omega_k_pres,t).'...
                                  + QuadRotation(interp1(simobj.pres_kin(i2).t_pres,simobj.pres_kin(i2).omega_pres,t),[y((i1-1)*7+4) -y(((i1-1)*7+5):((i1-1)*7+7)).']).';
                      Omega_k   = [ 0          -omega_k(3)  omega_k(2);
                                    omega_k(3)  0          -omega_k(1);
                                   -omega_k(2)  omega_k(1)  0      ];
                      dy((i1-1)*7+1:i1*7)  = [v;
                                              0.5*[0         -omega_k.';
                                                   omega_k   -Omega_k]*y(((i1-1)*7+4):((i1-1)*7+7))];
                       break
                   end
               end
            end

        end
        function dy = dynamic_ode(t,y,simobj,modelobj)
            clc
            disp("Solving... "+round(t/simobj.tspan(end)*100)+"%")
            f = zeros(7*length(modelobj.bodyobj)+6*length(modelobj.bodyobj),1);
            
            nKINEM = 7*length(modelobj.bodyobj);
            nKINET = 6*length(modelobj.bodyobj);

            for i1=1:length(modelobj.bodyobj)
                % Kinematics
                v       = y((nKINEM+(i1-1)*6+1):(nKINEM+(i1-1)*6+3));
                omega_k = y((nKINEM+(i1-1)*6+4):(nKINEM+(i1-1)*6+6));
                Omega_k   = [ 0        -omega_k(3)  omega_k(2);
                                    omega_k(3)  0        -omega_k(1);
                                   -omega_k(2)  omega_k(1)  0      ];
                f((i1-1)*7+1:i1*7)  = [v;
                                        0.5*[0         -omega_k.';
                                             omega_k   -Omega_k]*y(((i1-1)*7+4):((i1-1)*7+7))];
                % Kinetics
                f((nKINEM+6*(i1-1)+1):(nKINEM+6*(i1-1)+6)) = [zeros(3,1);
                                                              -Omega_k*modelobj.bodyobj(i1).J*omega_k]; 
            end
            f((nKINEM+1):(nKINEM+nKINET)) = f((nKINEM+1):(nKINEM+nKINET)) + modelobj.calculateForceAndTorque(t,y);
            dy = modelobj.MMatrix\f;
        end
        function g = gEq(x,modelobj)
            y = [x;zeros(6*length(modelobj.bodyobj),1)];
            g = [];
            for i1=1:length(modelobj.jointobj)
                g  = [g; modelobj.jointobj(i1).calculateConstraint(modelobj,0,y)];
            end
            if length(modelobj.jointobj) == 1 && modelobj.jointobj(1).type == "none"
                g = 0;
            end
        end
        function dy = Checkydot(t,y,resultobj)
            dy = interp1(resultobj.t,resultobj.ydot,t).';
        end
    end
end