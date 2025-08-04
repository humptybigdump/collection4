% function to read initial state from file
function [etp_c]=read_etp_new(etp_file)
fid=fopen(etp_file,'r');
comment=fgetl(fid); 
f_con=str2num(fgetl(fid)); %conversion factors
etp_c=[];
while feof(fid)==0;
help_array=str2num(fgetl(fid));
help_array(1)=f_con(1)*help_array(1); %convert units to si units
help_array(2)=f_con(2)*help_array(2); %convert units to si units
etp_c=[etp_c;help_array];
end
fclose(fid);
[kt lt]=size(etp_c);
