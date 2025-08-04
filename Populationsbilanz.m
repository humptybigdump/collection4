function [N] = Populationsbilanz(input,numerischeParameter,output,i,j,G)
%Diese Funktion löst die Populationsbilanz numerisch durch Anwendung 
%des expleziten Euler Vorwärtsverfahrens

dN_dt=-G*(output.N(j-1,i+1)-output.N(j-1,i-1))/((2*numerischeParameter.delta_L))-output.N(j-1,i)/input.tau;
N=dN_dt*numerischeParameter.delta_t+output.N(j-1,i);
end

