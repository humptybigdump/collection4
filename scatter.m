%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Übung 2
% Aufgabe 4
% Laura Lingel
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clear variabes
close all
clc

num = (1:1:20)';
fy = f(num);
gy = g(num);
summe= sum(fx, gx);


%% Scatter
figure;
x = linespace(0,20);
scatter(x, fy)
hold on
scatter(x, gy)
hold on
scatter(x,summe);
hold off