function [GTv] = page_rank_mult(H,a,alpha,v)
   
o = ones(length(H));
n = length(H);

a = full(double(a));
A1= ones(1,length(a)).*a;    % Zeile in A = 1/n, wenn Nullzeile in H   
A2 = A1*(1/n);      

S = H + A2;
G = alpha*S + (1-alpha)/n .*o;

GTv = G'*v; 
end 