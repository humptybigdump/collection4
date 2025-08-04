function [dy,e] = Pend_DAE2(t,y,par)
% Variables:
% y(1) = x
% y(2) = y
% y(3) = vx
% y(4) = vy
% y(5) = lambda
% y(6) = mu

g  = y(1)^2+y(2)^2-par.l^2;
G  = Pend_DAE_calcG(t,y,par);
v  = [y(3);
      y(4)];
lambda = y(5);
mu     = y(6);
dy = [v+G.'*mu;
      Pend_DAE_eqDyn(t,y,G,lambda,par);
      g;
      G*v];
end


