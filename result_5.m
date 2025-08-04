classdef result
    properties
        name  % name of the result set                  (string)
        t     % resulting time vector                   (nx1)
        y     % resulting states                        (nxm)
        ydot  % time deriv of resulting states          (nxm)
        outp  % additional output from the solver
        tcheck
        ycheck
    end
    methods
    end
end