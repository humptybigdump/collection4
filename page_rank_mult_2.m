function [GT_v] = page_rank_mult(H, a, alpha, v)
n = length(H);      %n: Anzahl Websites
a = full(double(a));
% dort, wo kein Link vorhanden -> 1/n
A1= ones(1,length(a)).*a;
A2 = A1*(1/n);

S = full(H) + A2;    % modifizierte Hyperlinkmatrix
G = alpha*S + (1 - alpha)*(1/n).*ones(n);    % google-Matrix
GT_v = G'*v;
end