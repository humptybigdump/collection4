function [G_v] = page_rank_mult(H,a,alpha,v)
% b) this function calculates the product of G^T*v
n = length(a);
S = H + 1/n*a.*ones(n,n);   % stochastic matrix
G = alpha*S+(1-alpha)/n*ones(n,n); % google matrix
G_v = G'*v;  % the product of G^T*v
end

