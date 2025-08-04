function [v0] = power_method(H,a,alpha,v0,tol)

for i=1:10000

valt = v0;
o = ones(length(H));
n = length(H);

a = full(double(a));
A1= ones(1,length(a)).*a;    % Zeile in A = 1/n, wenn Nullzeile in H   
A2 = A1*(1/n);      

S = H + A2;
G = alpha*S + (1-alpha)/n .*o; 

%G = alpha.*H + alpha.*A2 + (1-alpha)/n .*o; 

GTv = G'*v0;

v0 = GTv; %neues v

vnorm = norm(v0,1);
v0 = v0/vnorm;

err_k = norm((v0 - valt),1);
if err_k < tol
   break  
end 
i = i;

end