function dy = Pend_Min(t,y,par)
 % Variables:
 % y(1) = phi
 % y(2) = dphi

 
 dy = [y(2);
       -1/par.m*par.gamma/par.l*sin(y(1))];
end