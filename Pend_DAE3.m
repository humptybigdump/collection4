function [dy,e] = Pend_DAE3(t,y,par)
% Variables:
% y(1) = x
% y(2) = y
% y(3) = vx
% y(4) = vy
% y(5) = lambda

g  = y(1)^2+y(2)^2-par.l^2;
G  = Pend_DAE_calcG(t,y,par);
v  = [y(3);
      y(4)];
lambda = y(5);
dy = [v;
      Pend_DAE_eqDyn(t,y,G,lambda,par);
      g];
end


