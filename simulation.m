classdef simulation
    properties
        name
        type
        solver = @ode45
        tspan
        frames
        pres_kin
    end
    methods
        function resultobj = run(simobj,modelobj)
            resultobj      = result();
            resultobj.name = "Result_"+simobj.name+"_"+datestr(now()); 

            switch simobj.type
                case "kinematic_ode"
                    [t,y] = simobj.solver(@(t,y) simulation.kinematic_ode(t,y,simobj,modelobj),simobj.tspan,[zeros(3,1); 1; zeros(3,1)]);
                case "dynamic_ode"
                case "dynamic_dae"
            end
            resultobj.t = linspace(t(1),t(end),simobj.frames).';
            resultobj.y = interp1(t,y,resultobj.t);
                      
        end
    end
    methods(Static)
        function dy = kinematic_ode(t,y,simobj,modelobj)
            v         = interp1(simobj.pres_kin(1).t_pres,simobj.pres_kin(1).v_pres,t).'...
                      + QuadRotation(interp1(simobj.pres_kin(1).t_pres,simobj.pres_kin(1).v_k_pres,t),[y(4) y(5:7).']).';
            omega_k   = interp1(simobj.pres_kin(1).t_pres,simobj.pres_kin(1).omega_k_pres,t).'...
                      + QuadRotation(interp1(simobj.pres_kin(1).t_pres,simobj.pres_kin(1).omega_pres,t),[y(4) -y(5:7).']).';
            Omega_k   = [ 0        -omega_k(3)  omega_k(2);
                        omega_k(3)  0        -omega_k(1);
                       -omega_k(2)  omega_k(1)  0      ];
            dy        = [v;
                         0.5*[0         -omega_k.';
                              omega_k   -Omega_k]*y(4:7)];
        end
    end
end