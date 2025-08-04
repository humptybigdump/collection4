% function to read initial state from file
function [prec_c]=read_precip_new(precip_file)
fid=fopen(precip_file,'r')
comment=fgetl(fid); 
f_con=str2num(fgetl(fid)); %conversion factors
prec_c=[];
while feof(fid)==0;
help_array=str2num(fgetl(fid));
help_array(1)=f_con(1)*help_array(1); %convert units to si units
help_array(2)=f_con(2)*help_array(2); %convert units to si units
prec_c=[prec_c;help_array];
end
fclose(fid);
%[kt lt]=size(prec_c);
