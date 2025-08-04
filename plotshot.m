
close all; clear all;
addpath SegyMAT -begin


 file1="su/2Dfm.su";
 file2="su/2Dricker.su";


itr=[1:5:50]; % plot only these traces, negative if all
tracenorm=1; % apply trace normalization
xcur=1.0; % amplitude scaling 
T='exact'; 
c=1000.0; % correction velocity 
df=1.0;
% ------------------------
% read data
[Data1,SuTraceHeaders1,SuHeader1]=ReadSu(file1);
[Data2,SuTraceHeaders2,SuHeader2]=ReadSu(file2);

ns1=SuHeader1.ns;
dt1=SuHeader1.dt*10^-6;
t1=linspace(dt1, ns1*dt1, ns1);

ns2=SuHeader2.ns;
dt2=SuHeader2.dt*10^-6;
t2=linspace(dt2, ns2*dt2, ns2);

num_trace=[SuTraceHeaders1.TraceNumber];
offset=[SuTraceHeaders1.offset]*10^-3;
ntr=length(num_trace);

% Wind data
if itr>0,
    Data1w=Data1(:,itr);
    Data2w=Data2(:,itr);
    offsetw=offset(itr);
end 


xp=xcur*(offsetw(2)-offsetw(1));





% trace normalization
if tracenorm,
   for trace=1:length(offsetw)
        Data1w(:,trace)=Data1w(:,trace)/max(abs(Data1w(:,trace)));
        Data2w(:,trace)=Data2w(:,trace)/max(abs(Data2w(:,trace)));
   end
end



figure; hold on

 for trace=1:length(offsetw),
     plot(t1,-Data1w(:,trace)*xp+offsetw(trace),'k--','linewidth',1.0)
    plot(t2,Data2w(:,trace)*xp+offsetw(trace),'b--','linewidth',1.0)     
 end
 legend(file1,file2)
 hold off
% 
% set(gca,'Ydir','reverse')
axis xy
axis([ min(t1) max(t1) min(offsetw)-xp max(offsetw)+xp])
  ylabel('offset (m)');
  xlabel('time (s)');
%view(90,90);
