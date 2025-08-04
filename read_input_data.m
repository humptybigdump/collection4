function [ b_data b_datum header] = read_input_data( input_file)

%read_input_data reads input data from csv file using ';' as delimiter
%   Assumes first line to be a command line
%   Separates first column with date string inte separate variable. In
%   consequence the data file which is return to the main routine has one
%   colummn less than the original input


% read precipitation file using dlm read, daily precipitaton in deca mikrometers in 4 column
fid1=fopen(input_file)
header=fgetl(fid1);
b_data=[];
b_datum=[];
while 1 % excute all the comments while not the end of file is reach
   cdummy=fgetl(fid1);
   if size(cdummy)==0; %size returns the size of a vector or an arry, or 
       break;
   else
       ip=find(cdummy == ';'); % find return the positions within a vector or an array 
       for i=1:length(ip)
           cdummy(ip(i))=' ';
       end;
       data=sscanf(cdummy(ip(1):length(cdummy)), '%f'); % sscanf read data formated from a string or a file
       datum=sscanf(cdummy(1:ip(1)), '%s');
       b_data=[b_data;data']; % stores precipitation, discharge and cum precipitation in the working n
       b_datum=[b_datum;datum];
   end
end
fclose(fid1);
end

