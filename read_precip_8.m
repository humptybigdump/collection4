% function to read initial state from file
function [prec_c]=read_precip(precip_file)

prec_c=dlmread(precip_file,' ');
[kt lt]=size(prec_c);
