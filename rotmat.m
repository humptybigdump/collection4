function [rm] = rotmat(rmid, alpha)

%****************************************************
%
% Unterprogramm zum Aufstellen einer Rotations- oder
% Spiegelungsmatrix
%
% rmid	: Kennziffer ("Rotations-ID") fuer Art der 
%	  Rotationsmatrix
%	  1 : R1(alpha)
%	  2 : R2(alpha)
%	  3 : R3(alpha)
%	  4 : P1 (Spiegelung der 1-Achse)
%	  5 : P2 (Spiegelung der 2-Achse)
%	  6 : P3 (Spiegelung der 3-Achse)
%
% alpha	: Drehwinkel
% Drehung gemaess Rechter-Hand-Regel !
%
%*****************************************************

format long g

rm = zeros(3,3);


switch rmid

  case 1,			% Aufstellen einer R1-Drehmatrix
    cosa = cos(alpha);
    sina = sin(alpha);
    rm = [1 0 0; 0 cosa sina; 0 -sina cosa];

  case 2,			% Aufstellen einer R2-Drehmatrix
    cosa = cos(alpha);
    sina = sin(alpha);
    rm = [cosa 0 -sina; 0 1 0; sina 0 cosa];

  case 3,			% Aufstellen einer R3-Drehmatrix
    cosa = cos(alpha);
    sina = sin(alpha);
    rm = [cosa sina 0; -sina cosa 0; 0 0 1];

  case 4,			% Aufstellen einer P1-Spiegelungsmatrix
    rm = [-1, 0, 0; 0, 1, 0; 0, 0, 1];

  case 5,			% Aufstellen einer P2-Spiegelungsmatrix
    rm = [1 0 0; 0 -1 0; 0 0 1];

  case 6,			% Aufstellen einer P3-Spiegelungsmatrix
    rm = [1 0 0; 0 1 0; 0 0 -1];

end
