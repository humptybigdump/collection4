%%%%%%%%%%%%%%%%%%%%%%%%%
% Numerische Mathematik %
% WS 20/21              %
% Matlab-Blatt 2        %
% Lea Hansen            %
% Alexandra Schiefer    %
%%%%%%%%%%%%%%%%%%%%%%%%%

clc;
clear;
close all;

%% a) Daten einlesen
[H, a, URL] = load_data('math_kitdat.sec');
n = length(H);
% H  = H';     % Hinweis in Aufgabenstellung

%% b) Schreiben der Funktion page_rank_mult(H,a,alpha,v)
% Berechnung des Produkts GT_v fuer einen gegebenen Vektor v
% m.H. google-Matrix G mit Daempfungskonstante alpha

%% c) Schreiben der Funktion power_method(H,a,alpha,v0,tol)
% Berechnung und Rückgabe des Eigenvektors zum groessten Eigenwert 1 mit
% der Potenzmethode
% Startvektor: v0

%% d) Anwenden der Potenzmethode auf den Datensatz
to1 = 10^(-6);
alpha = 0.8;
v0 = zeros(n,1);
v0(1) = 1;

p = power_method(H, a, alpha, v0, to1);

p_ind = [p (1:1:n)'];
[temp_flip, order_flip] = sort(p_ind(:,1));
temp = flipud(temp_flip);
order = flipud(order_flip);
% Ausgabe der Tabelle mit den 10 relevantesten URLs
rank = (1:1:10)';
pageRank = temp(1:10);
URL = URL(order(1:10));
t = table(rank, pageRank, URL)