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
        beta = 1e3;
        abstol = 1e-3;
        reltol = 1e-6;
        axis = [-1 1 -1 1 -1 1];
    end
    methods
        function resultobj = run(simobj,modelobj)
            global transfer
            transfer = struct();
            global outp
            outp = struct();
            resultobj      = result();
            resultobj.name = "Result_"+simobj.name+"_"+datestr(now()); 
            sw_interp      = true;
            switch simobj.type
                case "kinematic_ode"
                    IC    = zeros(7*length(modelobj.bodyobj),1);
                    for i1=1:length(modelobj.bodyobj)
                        IC((i1-1)*7+4) = 1;
                    end
                    options = odeset('OutputFcn',@Outpt);
                    [t,y] = simobj.solver(@(t,y) kinematic_ode(t,y,simobj,modelobj),simobj.tspan,IC,options);
                case "dynamic_ode"
                    nKINEM = 7*length(modelobj.bodyobj);
                    nKINET = 6*length(modelobj.bodyobj);
                    IC    = zeros(nKINEM+nKINET,1); 
                    for i1=1:length(modelobj.bodyobj)
                        IC((nKINEM+(i1-1)*6+1):(nKINEM+(i1-1)*6+3)) = modelobj.bodyobj(i1).v0;
                        IC((nKINEM+(i1-1)*6+4):(nKINEM+(i1-1)*6+6)) = modelobj.bodyobj(i1).omega0;
                        IC((i1-1)*7+4) = 1;
                    end
                    options = odeset('OutputFcn',@Outpt,'Abstol',1e-4,'RelTol',1e-6,'Mass',modelobj.MMatrix);
                    [t,y] = simobj.solver(@(t,y) dynamic_ode(t,y,simobj,modelobj),simobj.tspan,IC,options);
                case "inverse_kinematics"
                    % Initial displacement
                    x0 = zeros(7*length(modelobj.bodyobj),1);
                    for i1=1:length(modelobj.bodyobj)
                        x0(7*(i1-1)+4)= 1;
                    end
                    % Solving the constraint equations
                    [x,simobj.fval] = simobj.solver(@(x) gEq(x,modelobj),x0);
                    resultobj.t = [0 1];
                    resultobj.y = [[x0.' zeros(6*length(modelobj.bodyobj),1).']; [x.' zeros(6*length(modelobj.bodyobj),1).']];
                    % Interpolating the solution according to prescribed
                    % time behaviour
                    resultobj = target_interp1(simobj,modelobj,resultobj);
                    sw_interp = false;
                case "inverse_dynamics"
                    % Initial displacement
                    x0 = zeros(7*length(modelobj.bodyobj),1);
                    for i1=1:length(modelobj.bodyobj)
                        x0(7*(i1-1)+4)= 1;
                    end
                    % Solving the constraint equations
                    [x,simobj.fval] = simobj.solver(@(x) gEq(x,modelobj),x0);
                    % Normalize q in x:
                    for i1=1:length(modelobj.bodyobj)
                       x((7*(i1-1)+4):(7*(i1-1)+7)) = x((7*(i1-1)+4):(7*(i1-1)+7))/norm(x((7*(i1-1)+4):(7*(i1-1)+7))); 
                    end
                    resultobj.t = [0 1];
                    resultobj.y = [[x0.' zeros(6*length(modelobj.bodyobj),1).']; [x.' zeros(6*length(modelobj.bodyobj),1).']];
                    % Interpolating the solution according to prescribed
                    % time behaviour
                    resultobj = target_interp1(simobj,modelobj,resultobj);
                    sw_interp = false;
                    [resultobj.tcheck,resultobj.ycheck] = ode45(@(t,y) simulation.Checkydot(t,y,resultobj),[resultobj.t(1) resultobj.t(end)],resultobj.y(1,:));
                case "baumgarte_dae"
                    nKINEM = 7*length(modelobj.bodyobj);
                    nKINET = 6*length(modelobj.bodyobj);
                    IC    = zeros(nKINEM+nKINET,1);
                    for i1=1:length(modelobj.bodyobj)
                        IC((nKINEM+(i1-1)*6+1):(nKINEM+(i1-1)*6+3)) = modelobj.bodyobj(i1).v0;
                        IC((nKINEM+(i1-1)*6+4):(nKINEM+(i1-1)*6+6)) = modelobj.bodyobj(i1).omega0;
                        IC((i1-1)*7+4) = 1;
                    end
                    M  = eye(length(IC),length(IC));
                    %M(1:nKINEM+nKINET,1:nKINEM+nKINET) = modelobj.MMatrix; 
                    if modelobj.jointobj(1).type ~= "none"
                     g  = simulation.calculateg(modelobj,0,IC);
                     IC = [IC;zeros(length(g),1)];
                     M  = eye(length(IC),length(IC));
                     M((nKINEM+nKINET+1):end,(nKINEM+nKINET+1):end) = zeros(length(g),length(g));
                    end
                     options = odeset('OutputFcn',@Outpt,'Mass',M,'RelTol',simobj.reltol,'AbsTol',simobj.abstol,'MaxStep',1e-2);
                     [t,y] = simobj.solver(@(t,y) baumgarte_dae(t,y,simobj,modelobj),simobj.tspan,IC,options);
            end
            if sw_interp
             resultobj.t = linspace(t(1),t(end),simobj.frames).';
             resultobj.y = interp1(t,y,resultobj.t);
            end  
            resultobj.outp = OutptInterp(outp,resultobj);
            clear outp transfer
        end
        
    end
    methods(Static)
        function dy = Checkydot(t,y,resultobj)
            dy = interp1(resultobj.t,resultobj.ydot,t).';
        end
        function g = calculateg(modelobj,t,y)
            g = [];
            if length(modelobj.jointobj) == 1 && modelobj.jointobj(1).type == "none"
                g = 0;
            else
                for i1=1:length(modelobj.jointobj)
                    g  = [g; modelobj.jointobj(i1).calculateConstraint(modelobj,t,y)];
                end
            end
        end
        function gDot = calculategDot(modelobj,t,y)
            gDot = [];
            if length(modelobj.jointobj) == 1 && modelobj.jointobj(1).type == "none"
                gDot = 0;
            else
                for i1=1:length(modelobj.jointobj)
                    gDot  = [gDot; modelobj.jointobj(i1).calculateConstraintDot(modelobj,t,y)];
                end
            end
        end
        function gDdot = calculategDdot(modelobj,t,y,dy)
            gDdot = [];
            if length(modelobj.jointobj) == 1 && modelobj.jointobj(1).type == "none"
                gDdot = 0;
            else
                for i1=1:length(modelobj.jointobj)
                    gDdot  = [gDdot; modelobj.jointobj(i1).calculateConstraintDdot(modelobj,t,y,dy)];
                end
            end
        end
        function H  = calculateH(modelobj,t,y)
            H = zeros(7*length(modelobj.bodyobj),6*length(modelobj.bodyobj));
            for i1=1:length(modelobj.bodyobj)
                q   = y(((i1-1)*7+4):((i1-1)*7+7));
                tmp = 0.5*[-q(2:4).';
                          q(1)*eye(3,3) + CrossMat(q(2:4))];
                H((7*(i1-1)+1):(7*(i1-1)+7),(6*(i1-1)+1):(6*(i1-1)+6)) = [eye(3,3)   zeros(3,3);
                                                                          zeros(4,3) tmp];
            end
        end
        function G = calculategGradient(g,x,modelobj,t,y)
            G = zeros(length(g),length(x));
            for i1=1:length(x)
                xp = x;
                delta = 1e-3;
                
                xp(i1) = xp(i1)+delta;
                gp = simulation.calculateg(modelobj,t,[xp;y((length(x)+1):end)]);
                G(:,i1) = G(:,i1) + (gp-g)./delta;               
            end

        end
                        %delta = 1i*1e-6;
                %G(:,i1) = G(:,i1) + imag(gp./imag(delta));
    end

end