function [G] = page_rank_mult(H,a,alpha,v0)

A = zeros(size(H));

spalten_summe = sum(H,1); %Berechnung der Spaltensummen (entweder null oder ein)

%% Bestimmung der Spalten mit Nullen falls vorhanden

j=1;
 for i=1:size(H,1)
     if spalten_summe(1,i)<0.99 %da Spaltensummen nur null oder eins sein können, findet <0.99 alle Nullerspalten
         
         fehler(j) = (i);   %speichert die Nummern der Nuller-Spalten
         j=j+1;
     end
     %spalte(i)=sum(H(1:size(H,1),i));
 end

%% zeilen in A die Null sind, ersetztn mit 1/n#
n = size(A,2);

for i=1:(size(fehler,2))
    A(:,fehler(1,i))= 1/n;  %leere Spalten auffüllen
end 

S=H+A;  % S ist eine stochastische Matrix, also alle Spaltensummen sind 1

%% Test, ob S noch Nullspalten hat
spalten_summen2 = sum(S,1); %berechnung der Spaltensummen
j=1;
 for i=1:size(S,1)
     if spalten_summen2(1,i)<0.99
         
         fehlerS(j) = (i);
         j=j+1;
     end
     %spalte(i)=sum(H(1:size(H,1),i));
 end

 %% Berechnung der Googlematrix
G = alpha * S + (1-alpha) * 1 / n *ones(n);

% Gv = G' * v;

end

