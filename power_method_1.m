%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%         NM Uebung2          %
%  Xingyu Wu,    2338934      %
%  Xiang Chen,   1985804      %
%  Wentao Lu     2272180      %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function [p] = power_method(H,a,alpha,v0,to1)
%UNTITLED4 此处显示有关此函数的摘要
%   此处显示详细说明
% [H,a,URL] = load_data('math_kitdat.sec');
% H=H';
% to1=6e-15;
n=length(H);
err=to1;
% d=find(sum(H,1)==0);%find dangling nodes
% for i=1:size(d)
%     H(:,d(i))=a/n;
% end
S = H + (a*ones(1,n))'./n;
% alpha=0.85;
% v0=zeros(9843,1);
% v0(1,1)=1;
G =alpha.*S+(1-alpha)/n.*ones(n);
% iter=0;
%v0 = v0/norm(v0,1);
while err>=to1%iter<200
    p = G*v0;
    p = p/norm(p,1);    
    err = norm(p-v0,1);
    v0 = p;
%     iter=iter+1;
end
clear('S');
clear('G');
%next=G*p;
%iter
return