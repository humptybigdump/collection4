(* ::Package:: *)

(*    By A. Niemunis and I. Melikayeva K. Staszewska 2013 -2020      *)

BeginPackage["FEM`Plane10xi`",{"FEM`Plane10BasicTools`","FEM`Plane10U`"} ]

 
getNshape3::usage = "Syntax: getNshape3[a, {x,e}]  returns the value of the shape function N_alpha (alpha = a)  of CPE3_  at dimensionless coords xi=x , eta = e 
                      The angle at first node (0,0) is rectangular the second node is (1,0) the third (0,1)  ";

getNshape4::usage = "Syntax: getNshape4[a, {x,e}]  returns the value of the shape function N_alpha (alpha = a)  of CPE4_  at dimensionless coords xi=x , eta = e ";

getNshape6::usage = "Syntax: getNshape6[a, {x,e}]  returns the value of the shape function N_alpha (alpha = a)  of CPE6_  at dimensionless coords xi=x , eta = e 
                      The angle at first node (0,0) is rectangular the second node is (1,0) the third (0,1) ";

getNshape8::usage = "Syntax: getNshape8[a, {x,e}]  returns the value of the shape function N_alpha (alpha = a)  of CPE4_  at dimensionless coords xi=x , eta = e ";

getNshape9::usage = "Syntax: getNshape9[a, {x,e}]  returns the value of the shape function N_alpha (alpha = a)  of CPE4_  at dimensionless coords xi=x , eta = e ";

getNshape3dd::usage = "Syntax:getNshape3dd[x, e]    returns  {shape, shapexi, shapeeta}  the values of all shape functions and all xi-derivatives
and all eta-derivatives  at dimensionless coordinates x=\[Xi] and e=\[Eta] of a 3-node element";

getNshape4dd::usage = "Syntax:getNshape4dd[x, e]    returns  {shape, shapexi, shapeeta}  the values of all shape functions and all xi-derivatives
    and all eta-derivatives  at dimensionless coordinates x=\[Xi] and e=\[Eta] of a 4-node element";
    
getNshape6dd::usage = "Syntax:getNshape6dd[x, e]    returns  {shape, shapexi, shapeeta}  the values of all shape functions and all xi-derivatives
    and all eta-derivatives  at dimensionless coordinates x=\[Xi] and e=\[Eta] of a 6-node element";    

getNshape8dd::usage = "Syntax:getNshape8dd[x, e]    returns  {shape, shapexi, shapeeta}  the values of all shape functions and all xi-derivatives
     and all eta-derivatives  at dimensionless coordinates x=\[Xi] and e=\[Eta] of a 8-node element";

getNshape9dd::usage = "Syntax:getNshape9dd[x, e]    returns  {shape, shapexi, shapeeta}  the values of all shape functions and all xi-derivatives \n
    and all eta-derivatives  at dimensionless coordinates x=\[Xi] and e=\[Eta] of a 9-node element";

getAllGPs::usage = "Syntax = getAllGPs[maxG_,  edge_: 0]  for all Guass points returns \n
		Coordinates \[Xi],\[Eta] of GP for 2D integration and the corresponding weights are obtained if edge == 0.  \n
		Coordinates  \[Xi],\[Eta]  for GP points on the edge number edge  can be obtained by specifying the argument edge != 0  \n.";

getAllGPsForTriangle::usage=" getAllGPsForTriangles[ maxG  ]  returns  coordinates \[Xi],\[Eta] of GP and the corresponding weights 
for 2D integration of a triangle  (new 12.12.2020) "; 		
	


(* ============================================== executables are private ==================================================================================== *)
Begin["`Private`"]
 


getNshape3[a_, {x_,e_}] :=  { 1-x-e , x , e }[[a]] //N;

getNshape4[a_, {x_,e_}] :=  { 1/4 (1 - e) (1 - x),  1/4 (1 - e) (1 + x), 1/4 (1 + e) (1 + x),  1/4 (1 + e) (1 - x)}[[a]] //N;

getNshape6[a_, {s_,t_}] :=  {(1-s-t )*(1-2*s - 2*t),  s*(2*s -1), t*(2*t - 1) ,   4*s *(1-s-t), 4*s*t, 4*t*(1-s-t) }[[a]] //N;

getNshape8[a_, {x_, e_}] :=  {1/4 (1 - e) (1 - x) (-1 - e - x),
     1/4 (1 - e) (1 + x) (-1 - e + x),
     1/4 (1 + e) (1 + x) (-1 + e + x),
     1/4 (1 + e) (1 - x) (-1 + e - x),
     1/2 (1 - e) (1 - x^2),
     1/2 (1 - e^2) (1 + x),
     1/2 (1 + e) (1 - x^2),
     1/2 (1 - e^2) (1 - x)}[[a]] //N;
     
getNshape9[a_, {x_, e_}] :=  {1/4 (1 - e) e (1 - x) x,
      -(1/4) (1 - e) e x (1 + x),
     1/4 e (1 + e) x (1 + x),
    -(1/4) e (1 + e) (1 - x) x,
     -(1/2) (1 - e) e (1 - x^2),
      1/2 (1 - e^2) x (1 + x),
     1/2 e (1 + e) (1 - x^2),
     -(1/2) (1 - e^2) (1 - x) x,
     (1 - e^2) (1 - x^2)   }[[a]] //N ;
     
getNshape3dd[x_, e_] := Module[{ shape, shapexi, shapeeta},
   shape = { 1-x-e , x , e };
   shapexi = {-1,1,0};
   shapeeta = {-1,0,1};
   {shape, shapexi, shapeeta} ];   
   
getNshape6dd[s_, t_] := Module[{ shape, shapexi, shapeeta}, (*  first corner nodes (0,0), (0,1) , (1,0) then mid-side nodes , first angle  90\[Degree]    *)
   shape = {(1-s-t )*(1-2*s - 2*t),  s*(2*s -1), t*(2*t - 1) ,   4*s *(1-s-t), 4*s*t, 4*t*(1-s-t) }; 
   shapexi = {-3+4 s+4 t,-1+4 s,0,-4 (-1+2 s+t),4 t,-4 t} ;
   shapeeta = {-3+4 s+4 t,0,-1+4 t,-4 s,4 s,-4 (-1+s+2 t)};
   {shape, shapexi, shapeeta} ];     
   

getNshape4dd[x_, e_] := Module[{ shape, shapexi, shapeeta},
   shape = { 1/4 (1 - e) (1 - x),  1/4 (1 - e) (1 + x), 1/4 (1 + e) (1 + x),  1/4 (1 + e) (1 - x)};
   shapexi = {1/4 (-1 + e), (1 - e)/4, (1 + e)/4,  1/4 (-1 - e)};
   shapeeta = {1/4 (-1 + x), 1/4 (-1 - x), (1 + x)/4, ( 1 - x)/4};
   {shape, shapexi, shapeeta} ];
   
 getNshape8dd[x_, e_] := Module[{shape8, shape8xi, shape8eta},
   shape8 = {1/4 (1 - e) (1 - x) (-1 - e - x),
     1/4 (1 - e) (1 + x) (-1 - e + x),
     1/4 (1 + e) (1 + x) (-1 + e + x),
     1/4 (1 + e) (1 - x) (-1 + e - x),
     1/2 (1 - e) (1 - x^2),
     1/2 (1 - e^2) (1 + x),
     1/2 (1 + e) (1 - x^2),
     1/2 (1 - e^2) (1 - x)} //N;
   shape8xi = {-(1/4) (1 - e) (1 - x) - 1/4 (1 - e) (-1 - e - x),
     1/4 (1 - e) (1 + x) + 1/4 (1 - e) (-1 - e + x),
     1/4 (1 + e) (1 + x) +   1/4 (1 + e) (-1 + e + x),
    -(1/4) (1 + e) (1 - x) -  1/4 (1 + e) (-1 + e - x),
      -(1 - e) x,
      1/2 (1 - e^2),
      -(1 + e) x,
      1/2 (-1 + e^2)} //N;
   shape8eta = {-(1/4) (1 - e) (1 - x) -
      1/4 (1 - x) (-1 - e - x), -(1/4) (1 - e) (1 + x) -  1/4 (1 + x) (-1 - e + x),
     1/4 (1 + e) (1 + x) + 1/4 (1 + x) (-1 + e + x),
     1/4 (1 + e) (1 - x) + 1/4 (1 - x) (-1 + e - x),
     1/2 (-1 + x^2),
      -e (1 + x),
      1/2 (1 - x^2),
     -e (1 - x)}//N;
   {shape8, shape8xi, shape8eta}];
   
 getNshape9dd[x_, e_] := Module[{shape9, shape9xi, shape9eta},
   shape9 = {1/4 (1 - e) e (1 - x) x,
      -(1/4) (1 - e) e x (1 + x),
     1/4 e (1 + e) x (1 + x),
    -(1/4) e (1 + e) (1 - x) x,
     -(1/2) (1 - e) e (1 - x^2),
      1/2 (1 - e^2) x (1 + x),
     1/2 e (1 + e) (1 - x^2),
     -(1/2) (1 - e^2) (1 - x) x,
     (1 - e^2) (1 - x^2)   };
   shape9xi = {1/4 (1 - e) e (1 - x) - 1/4 (1 - e) e x,
     -(1/4) (1 - e) e x - 1/4 (1 - e) e (1 + x),
     1/4 e (1 + e) x +  1/4 e (1 + e) (1 + x),
     -(1/4) e (1 + e) (1 - x) +   1/4 e (1 + e) x,
      (1 - e) e x,
      1/2 (1 - e^2) x +   1/2 (1 - e^2) (1 + x),
      -e (1 + e) x,
     -(1/2) (1 - e^2) (1 - x) +    1/2 (1 - e^2) x,
     -2 (1 - e^2) x};
   shape9eta = {1/4 (1 - e) (1 - x) x -    1/4 e (1 - x) x,
    -(1/4) (1 - e) x (1 + x) + 1/4 e x (1 + x),
     1/4 e x (1 + x) + 1/4 (1 + e) x (1 + x),
     -(1/4) e (1 - x) x -    1/4 (1 + e) (1 - x) x,
    -(1/2) (1 - e) (1 - x^2) +    1/2 e (1 - x^2),
     -e x (1 + x),
     1/2 e (1 - x^2) + 1/2 (1 + e) (1 - x^2),
     e (1 - x) x,
    -2 e (1 - x^2)};
   {shape9, shape9xi, shape9eta}];


getAllGPsForTriangle[ maxG_ ] := Module[{ out}, 
If[ maxG == 1, out = {{ {1 ,1}/3 ,  1/2 } } ]  ; 
(*  If[ maxG == 3, out = { {{2,  1}/6 , 1/6}   , {{1,   2}/6, 1/6 } ,  {{1,   1}/6, 1/6}  } ];  *) 
If[ maxG == 3, out = { {{1,  0}/2 , 1/6}   , {{1,   1}/2, 1/6 } ,  {{0,   1}/2, 1/6}  } ]; 
If[ maxG != 1 && maxG != 3 , Print[ "getAllGPsForTriangles error: surface integration for triangles implemented only with 1 or 3 GPs " ]; Abort[]; ];
out// N 
] ; 

getAllGPs[maxG_,  edge_: 0] :=
  Module[ {Pn, p,  x, w, coordsGP, weightsGP, one,
    xx = {{0},
       {-0.5773502691896258`, 0.5773502691896258`},
       {-0.7745966692414834`, 0, 0.7745966692414834`},
       {-0.8611363115940526`, -0.33998104358485626`,    0.33998104358485626`, 0.8611363115940526`},
       {-0.9061798459386641`, -0.538469310105683`, 0,   0.538469310105683`, 0.9061798459386641`},
       {-0.932469514203152`, -0.6612093864662645`, -0.23861918608319718`, 0.23861918608319718`, 0.6612093864662645`,   0.932469514203152`},
       {-0.9491079123427586`, -0.7415311855993945`, -0.4058451513773971`, 0, 0.4058451513773971`, 0.7415311855993945`,   0.9491079123427586`}  },
    ww = {{2},
        {0.9999999999999998`, 0.9999999999999998`},
       {0.5555555555555555`, 0.8888888888888888`,   0.5555555555555555`},
       {0.34785484513745396`, 0.6521451548625462`,    0.6521451548625462`, 0.34785484513745396`},
       {0.23692688505618897`, 0.4786286704993667`,     0.5688888888888889`, 0.4786286704993667`, 0.23692688505618897`},
       {0.17132449237917025`, 0.3607615730481383`,  0.46791393457269087`, 0.46791393457269087`, 0.3607615730481383`,  0.17132449237917025`},
       {0.12948496616886954`, 0.27970539148927664`,    0.3818300505051187`, 0.4179591836734694`, 0.3818300505051187`,   0.27970539148927664`, 0.12948496616886954`} }
     },
  If[ maxG > 7 || maxG < 1, Print[Style["Error in getAllGPs: maxG=", 14,Red, Bold], Style[maxG ,14, Red, Bold], Style[" out of range [1,7]. Check getUGaussInt  ", 14,Red, Bold]]; Abort[] ];
  If[ edge > 4 || maxG < 0, Print[Style["Error in getAllGPs: edge=", 14,Red, Bold], Style[edge, 14, Red, Bold], Style[" out of range [0,4]. ", 14,Red, Bold]]; Abort[] ];
   x = xx[[ maxG ]] ; 
    w = ww[[ maxG ]];
     If[ edge >= 1, one = Array[1 &, maxG];
     If[ edge == 1, coordsGP  = Transpose[{x,-one}  ]];
     If[ edge == 2,  coordsGP  = Transpose[ { one, x} ]];
     If[ edge == 3,  coordsGP  = Transpose[ {x, one}  ]];
     If[ edge == 4,  coordsGP  = Transpose[ {-one, x}  ]];
    weightsGP = w; ];
    If[edge == 0 , coordsGP=Array[0&,{maxG*maxG,2}];
                   Do[coordsGP[[(i-1)*maxG+1;;i*maxG,1]]=x;
                      coordsGP[[(i-1)*maxG+1;;i*maxG,2]]=x[[i]];
                   ,{i,1,maxG}];
                   weightsGP = Flatten[ Outer[Times, w, w] ];
    ];
Transpose[{coordsGP , weightsGP }]
];


End[]
EndPackage[ ];
$Context = "FEM`Plane10xi`";

Print[ Style["You are in the context FEM`Plane10xi` that provides ",Bold], "
         getNshape3, getNshape4, getNshape8, getNshape9                                         (*shape functions*)
         getNshape3dd, getNshape4dd, getNshape8dd, getNshape9dd                                 (*shape functions and their derivatives*)
         getAllGPs   getAllGPsForTriangle                                                        (*Gauss integration accuracy*) 
 "];
