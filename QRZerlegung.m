%% Autor: Laura Lingel
%% Übung 4: QR-Zerlegung

clear
clc

A = randi([1 10],20,20);
b = randi([1 10],20,1);
[Q,R]=qr(A);
y = linsolve(Q, b);
x = linsolve(R, y);

test = linsolve(A,b);
Ergebnis = test -x;
