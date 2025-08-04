%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%         NM Uebung2          %
%  Xingyu Wu,    2338934      %
%  Xiang Chen,   1985804      %
%  Wentao Lu     2272180      %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [mult] = page_rank_mult(H,a,alpha,v)
%UNTITLED3 此处显示有关此函数的摘要
%   此处显示详细说明
%[H,a,URL] = load_data('math_kitdat.sec');
%H=H';
n=length(H);
% d=find(sum(H,1)==0);%find dangling nodes
% for i=1:size(d)
%     H(:,d(i))=a/n;
% end
S = H + (a*ones(1,n))'./n;
%alpha=0.85;
%v=zeros(9843,1);
%v(1,1)=1;
G =alpha.*S+(1-alpha)/n.*ones(n);
mult = G*v;
clear('G');

return

