% function to read initial state from file
function [Conc_l]=readini_conc(iniconcentration_file,z,dim)

init=dlmread(iniconcentration_file,' ');
[m_i np] =size(init); %m_i number of observation values
tiefe=zeros(m_i,1);
tiefe2=zeros(m_i,1);
Conc_l=zeros(dim,1);
 for i=1:m_i
  C_ini    = init(i,1);
  tiefe(i) = init(i,2);
  tiefe2(i) = init(i,3);
  pos =find (z  <= -tiefe(i) & z  > -tiefe2(i));
  for j= 1:length(pos)
   Conc_l(pos(j))=C_ini;
  end
 end
end

