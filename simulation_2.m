classdef simulation
    properties
        name
        type
        solver = @ode45
        tspan
        frames
        pres_kin
        axis = [-1 1 -1 1 -1 1];
    end
    methods
        function resultobj = run(simobj,modelobj)
            resultobj      = result();
            resultobj.name = "Result_"+simobj.name+"_"+datestr(now()); 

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
            end
            resultobj.t = linspace(t(1),t(end),simobj.frames).';
            resultobj.y = interp1(t,y,resultobj.t);
                      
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
                      Omega_k   = [ 0        -omega_k(3)  omega_k(2);
                                    omega_k(3)  0        -omega_k(1);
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
    end
end