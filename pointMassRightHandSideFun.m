function [dxdt_,varargout] = pointMassRightHandSideFun(t_,x_,u_,m_)
    % A function that evaluates the right-hand-side of the point mass system.
    arguments
        t_            (1,1) double {mustBeNumeric} % time
        x_            (2,1) double {mustBeNumeric} % state x = [pos, vel]
        u_            (:,:) {mustBeNumericOrStruct} % input
        m_            (1,1) double {mustBeNumeric} % mass of point
    end
    if isstruct(u_)
        u = interp1(u_.time,u_.data.',t_,'previous','extrap').';
    else
        u = u_;
    end
    A = [0 1;
         0 2];
    b = [0;1/m_];
    dxdt_ = A*x_ + b*u;
    %
    if nargout > 1
        varargout{1} = A;
        if nargout > 2
            varargout{2} = b;
        end
    end
end
