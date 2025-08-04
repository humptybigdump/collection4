%  
% INPUT PARAMETERS
%

%  profile and panels
%  ------------------
prf.provideGeometry = false;         %  provide geometry or use NACA 4-digit
prf.geometryFilename = 'afxyz.txt'; % geometry file
prf.naca = [4 4 1 2];               %  NACA 4-digit profile 
prf.noSkew  = true;                 %  if true neglects profile skewness
prf.sharpTE = true;                %  if true modifies NACA prf for sharp trailing edge
prf.c = 1;                          %  prf chord length 
prf.M = 80*2;                       %  number of nodes on each surface (total number of nodes is 2M-1)
prf.pmode = 2;                      %  panelization mode: 1 (more nodes in middle) 2 (more nodes at LE and TE)

%  Flow
%  ----
flo.alfa = 0*pi/180;         %  Angle of attack 
flo.Uinfty=1;                %  velocity of outer flow
