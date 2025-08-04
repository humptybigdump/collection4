function [p] = power_method(H,a,alpha,v0,tol)
% computes and gives out the eigenvector 

for k=1:100              % 100 iterations
    v0 = v0/norm(v0,1);  % normalised vector
    v= page_rank_mult(H,a,alpha,v0);  % call the function page_rank_mult calculate the product of G^T*v 
    err_k = norm(v-v0,1);
    if err_k < tol       % interuption criteria
        break
    end
    v0 = v;
end
p = v;
end

