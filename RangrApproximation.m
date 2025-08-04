%% Autor: Laura Lingel
%% Übung 4: RangrApproximation

clear
clc

A = imread('Berge.JPG');
newA= rgb2gray(A);
imshow(newA);
rk = rank(double(newA));
N = 200;
[U,S,V]=svd(double(newA));
figure
plot(diag(S(1:100,1:100)));
showrank = @(n) imagesc(U(:,1:n)*S(1:n,1:n)*V(:,1:n)');
colormap(gray)
rankvals = [1 3 10 30];
set(0,'DefaultAxesFontSize', 10)
for m=1:4
    subplot(2,2,m)
    showrank(rankvals(m)), axis off image
    title(['Rank ' num2str(rankvals(m))])
end
set(0,'DefaultAxesFontSize', 16)
clf
showrank(100); axis off image



