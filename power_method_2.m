function[p] = power_method(H, a, alpha, v0, to1)
n = length(H);
v = zeros(size(H));
GT_v = zeros(size(H));
v(:,1) = v0;

for i=2:1:n
    v(:,i-1) = v(:,i-1)/norm(v(:,i-1),1);
    GT_v(:,i) = page_rank_mult (H, a, alpha, v(:,i-1));
    v(:,i) = GT_v(:,i);
    if norm((v(:,i)-v(:,i-1)), 1) < to1
        break
    end
end

p = GT_v(:,i-1);
end