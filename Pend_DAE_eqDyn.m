function dy = Pend_DAE_eqDyn(t,y,G,lambda,par)
  M  = par.m*eye(2,2);
  mg = par.m*[0;
              par.gamma];
  dy = M\(mg+G.'*lambda);
end