function p = power_method(H,a,alpha,v0,tol)

G = page_rank_mult(H,a,alpha,v0);

iter_stop = 1;      % Stop-Wert
v_k = v0;           % Startvektor zuweisen
zaehler =0;         

while iter_stop == 1
    if zaehler ==1
        v_k = v_kplus1;     % soll nicht beim ersten Durchlauf verwendet werden
    end
    v_kplus1 = G' * v_k;
    v_kplus1 = v_kplus1 / norm(v_kplus1,1);   % Normalisierung
    
    if norm(v_kplus1 - v_k) < tol   % Toleranz testen
        iter_stop = 0;
    end
    zaehler =1;
    
end
p = v_kplus1;

end