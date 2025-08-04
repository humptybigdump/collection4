(* ::Package:: *)

(*  Fe  By A. Niemunis and I. Melikayeva 2013 -2020   *) 


BeginPackage["FEM`Plane10FEexotic`"]


getNshape4ddHE::usage = "Syntax:getNshape4ddHE[x_,e_]  hierarchical element  shape functions and their derivatives wrt \[Xi] and \[Eta] at  \[Xi] = x and \[Eta] = e.  
A quick version";

getStiffHE::usage = "Syntax =  getStiffHE[e_, xxe_,   {maxG_,  maxGredu_, maxGRHS_}]   
returns  {allKK , RHSR } i.e. the two dimensional stiffness matrix of the element and the RHS vector.  
This routine uses  hierarhical formulation with static condensation.";

postProcessHE::usage = "Syntax:    outEl = postProcessHE[e_, uue_, xxe_,  {maxG_,  maxGredu_, maxGRHS_} ]
for  element  e  of type HE (plane strain)  returns a list of maxG*maxG records each containing  ({xxG, uuG, epsilon , stress} // Flatten )
namely: position, displacement, strain stress.
The list of element displacements is uue and the list of nodal coordinates is xxe.
The returned matrix outEl is the list of nGP such records wherein nGP is the number of GP in the current element.";


(* ============================================== executables are private ==================================================================================== *)
Begin["`Private`"]
Needs["FEM`Plane10U`"];
Needs["FEM`Plane10BasicTools`"];


getNshape4ddHE[x_,e_] :=
  Module[ {shape, shapexi, shapeeta} ,
  shape =  {1/4 (-1+ e) (-1+ x),-(1/4) (-1+ e) (1+ x),1/4 (1+ e) (1+ x),-(1/4) (1+ e) (-1+ x),-(1/4) Sqrt[3/2] (-1+ e) (-1+ x^2),1/4 Sqrt[3/2] (-1+ e^2) (1+ x),1/4 Sqrt[3/2] (1+ e) (-1+ x^2),-(1/4) Sqrt[3/2] (-1+ e^2) (-1+ x),-(1/4) Sqrt[5/2] (-1+ e)  x (-1+ x^2),1/4 Sqrt[5/2]  e (-1+ e^2) (1+ x),1/4 Sqrt[5/2] (1+ e)  x (-1+ x^2),-(1/4) Sqrt[5/2]  e (-1+ e^2) (-1+ x),-(1/16) Sqrt[7/2] (-1+ e) (1-6  x^2+5  x^4),1/16 Sqrt[7/2] (1-6  e^2+5  e^4) (1+ x),1/16 Sqrt[7/2] (1+ e) (1-6  x^2+5  x^4),-(1/16) Sqrt[7/2] (1-6  e^2+5  e^4) (-1+ x),-((3 (-1+ e)  x (3-10  x^2+7  x^4))/(16 Sqrt[2])),(3  e (3-10  e^2+7  e^4) (1+ x))/(16 Sqrt[2]),(3 (1+ e)  x (3-10  x^2+7  x^4))/(16 Sqrt[2]),-((3  e (3-10  e^2+7  e^4) (-1+ x))/(16 Sqrt[2])),-(1/32) Sqrt[11/2] (-1+ e) (-1+15  x^2-35  x^4+21  x^6),1/32 Sqrt[11/2] (-1+15  e^2-35  e^4+21  e^6) (1+ x),1/32 Sqrt[11/2] (1+ e) (-1+15  x^2-35  x^4+21  x^6),-(1/32) Sqrt[11/2] (-1+15  e^2-35  e^4+21  e^6) (-1+ x),(-1+ e^2) (-1+ x^2),(-1+ e^2)  x (-1+ x^2), e (-1+ e^2) (-1+ x^2),1/2 (-1+ e^2) (1-4  x^2+3  x^4), e (-1+ e^2)  x (-1+ x^2),1/2 (1-4  e^2+3  e^4) (-1+ x^2)};
  shapexi = {1/4 (-1+ e),(1- e)/4,(1+ e)/4,1/4 (-1- e),-(1/2) Sqrt[3/2] (-1+ e)  x,1/4 Sqrt[3/2] (-1+ e^2),1/2 Sqrt[3/2] (1+ e)  x,-(1/4) Sqrt[3/2] (-1+ e^2),-(1/4) Sqrt[5/2] (-1+ e) (-1+3  x^2),1/4 Sqrt[5/2]  e (-1+ e^2),1/4 Sqrt[5/2] (1+ e) (-1+3  x^2),-(1/4) Sqrt[5/2]  e (-1+ e^2),-(1/4) Sqrt[7/2] (-1+ e)  x (-3+5  x^2),1/16 Sqrt[7/2] (1-6  e^2+5  e^4),1/4 Sqrt[7/2] (1+ e)  x (-3+5  x^2),-(1/16) Sqrt[7/2] (1-6  e^2+5  e^4),-((3 (-1+ e) (3-30  x^2+35  x^4))/(16 Sqrt[2])),(3  e (3-10  e^2+7  e^4))/(16 Sqrt[2]),(3 (1+ e) (3-30  x^2+35  x^4))/(16 Sqrt[2]),-((3  e (3-10  e^2+7  e^4))/(16 Sqrt[2])),-(1/16) Sqrt[11/2] (-1+ e)  x (15-70  x^2+63  x^4),1/32 Sqrt[11/2] (-1+15  e^2-35  e^4+21  e^6),1/16 Sqrt[11/2] (1+ e)  x (15-70  x^2+63  x^4),1/32 Sqrt[11/2] (1-15  e^2+35  e^4-21  e^6),2 (-1+ e^2)  x,(-1+ e^2) (-1+3  x^2),2  e (-1+ e^2)  x,2 (-1+ e^2)  x (-2+3  x^2), e (-1+ e^2) (-1+3  x^2),(1-4  e^2+3  e^4)  x};
  shapeeta = {1/4 (-1+ x),1/4 (-1- x),(1+ x)/4,(1- x)/4,-(1/4) Sqrt[3/2] (-1+ x^2),1/2 Sqrt[3/2]  e (1+ x),1/4 Sqrt[3/2] (-1+ x^2),-(1/2) Sqrt[3/2]  e (-1+ x),-(1/4) Sqrt[5/2]  x (-1+ x^2),1/4 Sqrt[5/2] (-1+3  e^2) (1+ x),1/4 Sqrt[5/2]  x (-1+ x^2),-(1/4) Sqrt[5/2] (-1+3  e^2) (-1+ x),-(1/16) Sqrt[7/2] (1-6  x^2+5  x^4),1/4 Sqrt[7/2]  e (-3+5  e^2) (1+ x),1/16 Sqrt[7/2] (1-6  x^2+5  x^4),-(1/4) Sqrt[7/2]  e (-3+5  e^2) (-1+ x),-((3  x (3-10  x^2+7  x^4))/(16 Sqrt[2])),(3 (3-30  e^2+35  e^4) (1+ x))/(16 Sqrt[2]),(3  x (3-10  x^2+7  x^4))/(16 Sqrt[2]),-((3 (3-30  e^2+35  e^4) (-1+ x))/(16 Sqrt[2])),1/32 Sqrt[11/2] (1-15  x^2+35  x^4-21  x^6),1/16 Sqrt[11/2]  e (15-70  e^2+63  e^4) (1+ x),1/32 Sqrt[11/2] (-1+15  x^2-35  x^4+21  x^6),-(1/16) Sqrt[11/2]  e (15-70  e^2+63  e^4) (-1+ x),2  e (-1+ x^2),2  e  x (-1+ x^2),(-1+3  e^2) (-1+ x^2), e (1-4  x^2+3  x^4),(-1+3  e^2)  x (-1+ x^2),2  e (-2+3  e^2) (-1+ x^2)};
   {shape, shapexi, shapeeta} // N  ];


getStiffHE[e_, xxe_,  {maxG_,  maxGredu_, maxGRHS_}] :=
  Module[{xxG,   bodyforce, Estiff, a, b, Na, dNadx, dNady, dV, B,   allR, iG, i, allKK,  KK, Kuu, Kuc, Kcu, Kcc, Ru, Rc,
    KR, RHSR, edge, aList, Nb, dS, R, allK, allRHS,  NaALL, dNadxALL, dNadyALL, dVAll, NaALLR,
    dNadxALLR, dNadyALLR, dVAllR, NbALL, dSALL, nnode = 30},
   If[maxG <7, Print[Style["Error in getStiffHE: Number of Gauss integration points maxG=", 14, Red, Bold],Style[maxG , 14, Red, Bold],Style[" is to low for the chosen CPE4HE element. maxG = 7 is expected. Check getUGaussInt."  , 14, Red, Bold]]; Abort[];  ];
   If[maxGRHS<7, Print[Style[ "Error: Number of Gauss integration points maxGRHS= " , 14, Red, Bold],Style[maxGRHS , 14, Red, Bold],Style[" is to low for the chosen CPE4HE element. maxGRHS = 7 is expected. Check getUGaussInt"  , 14, Red, Bold]]; Abort[];  ];
   B = Array[0 &, {nnode, 3, 2}];
   allKK = Array[{{0, 0}, {0, 0}} &, {nnode, nnode}];
   R = Array[{0, 0} &, nnode] ;
   bodyforce = getUBodyForce[e,  (Plus @@ xxe)/nnode  ];  (* evaluate body force at gravity centre of the element *)
   Estiff = getUElasticPlaneStrainStiffness[e,  (Plus @@ xxe)/nnode] ;
  (*   not condensated stiffness allKK 30x20 blocks 2x2 calculated from  surface integration over all GP   *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];
   For[iG = 1, iG <= maxG*maxG, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],  dNadx[[a]]  }  },{a,nnode}];
     Do[  allKK[[ a, b]] += dV *Transpose[ B[[a]]   ].Estiff. B[[b]]  ,{a,nnode},{b,nnode}];
    ]; (*iG*)
   (* contributions to the RHS from initial strains and stresses anf from the body forces (surface integral) *)
   {NaALLR, dNadxALLR, dNadyALLR, dVAllR} =   getCartD[xxe, maxGRHS];
    For[iG = 1, iG <= maxGRHS*maxGRHS, iG++,
    {Na, dNadx, dNady, dV} =  {NaALLR, dNadxALLR, dNadyALLR, dVAllR}[[All,iG]];
    xxG = Na[[1 ;; 4]].xxe;
    Do[ B[[a]] = {{dNadx[[a]], 0}, {0, dNady[[a]]}, {dNady[[a]],  dNadx[[a]]}}  ,{a,nnode}];
    Do[ R[[a]] += dV*(Transpose[B[[a]]].Estiff.(getUStrain0[e,xxG][[1;;3]] )) - dV*(Transpose[B[[a]]].(getUStress0[e,xxG][[1;;3]] )) +  dV*Na[[a]]*bodyforce, {a,nnode}  ]
    ;](*iG RHS*);
    (*  contributions to the RHS from  tractions via user's routine getUTraction *)
   For[  edge = 1, edge <= 4, edge++,
     aList = { {1, 2, 5, 9, 13, 17, 21} , {2, 3, 6, 10, 14, 18,  22}, {3, 4, 7, 11, 15, 19, 23}, {4, 1, 8, 12, 16, 20, 24}}[[ edge]];
     {NbALL, dSALL} = getNadS[edge, xxe, maxGRHS];
      For[ iG = 1, iG <= maxG, iG++,
      {Nb, dS} =  {NbALL, dSALL} [[All,iG]];
       Do[  R[[  aList[[a]]   ]] +=    Nb[[ aList[[a]] ]]* getUTraction[e,edge]*dS ,{a,1, Length[aList]}];
      ] ;  (* for iG on the edge loop *);
    ];  (* next edge *) ;
   KK = flattenBlockMatrix[allKK]; allR = Flatten[R];
   Kuu = KK[[1 ;; 8, 1 ;; 8]];     Kuc = KK[[1 ;; 8, 9 ;; 60]];
   Kcu = KK[[9 ;; 60, 1 ;; 8]];   Kcc = KK[[9 ;; 60, 9 ;; 60]];
   Ru = allR[[1 ;; 8]]; Rc = allR[[9 ;; 60]];
   KR = Chop[(Kuu - Kuc.Inverse[Kcc].Kcu), 10^-8];  (* static condensation of stiffness from a 60x60 to 8x8 matrix *)
   RHSR = Chop[(Ru - Kuc.Inverse[Kcc].Rc), 10^-8];    (* static condensation of RHS from a 60  to 8   *)
   (*allK = splitToSquareBlocks[ KR , 2 ];
   allRHS = Partition[RHSR, 2];*)
   {KR, RHSR}
];


(*calculation and graphic presentation of stresses and strains in HE-element*)
postProcessHE[e_, uue_, xxe_,  {maxG_,  maxGredu_, maxGRHS_} ] :=
  Module[{xxG,  bodyforce, Estiff, a, b, Na, dNadx, dNady, dV, B,  allR, iG, i, allKK, KK, Kuu, Kuc, Kcu, Kcc, p, Ru, Rc,
    KR, RHSR, edge, aList, Nb, dS, R, allK, allRHS, NaALL, dNadxALL, dNadyALL, dVAll, NaALLR, dNadxALLR, dNadyALLR, dVAllR, NbALL,
   dSALL, cc, uu, epsilon, uuG, stress, nnode=30,outEl},
   B = Array[0 &, {nnode, 3, 2}];
   allKK = Array[{{0, 0}, {0, 0}} &, {nnode, nnode}];
   R = Array[{0, 0} &, nnode] ;
   bodyforce = getUBodyForce[e,  (Plus @@ xxe)/nnode  ];  (* evaluate body force at gravity centre of the element *)
   Estiff = getUElasticPlaneStrainStiffness[ e,  (Plus @@ xxe)/nnode ] ;
  (*   not condensated stiffness allKK 30x20 blocks 2x2 calculated from  surface integration over all GP   *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];
   For[iG = 1, iG <= maxG*maxG, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],  dNadx[[a]]  }  },{a,nnode}];
     Do[  allKK[[ a, b]] += dV *Transpose[ B[[a]]   ].Estiff. B[[b]]  ,{a,nnode},{b,nnode}];
    ]; (*iG*)
   (* contributions to the RHS from initial strains and stresses anf from the body forces (surface integral) *)
   {NaALLR, dNadxALLR, dNadyALLR, dVAllR} =   getCartD[xxe, maxGRHS];
    For[iG = 1, iG <= maxGRHS*maxGRHS, iG++,
    {Na, dNadx, dNady, dV} =  {NaALLR, dNadxALLR, dNadyALLR, dVAllR}[[All,iG]];
    xxG = Na[[1 ;; 4]].xxe;
    Do[ B[[a]] = {{dNadx[[a]], 0}, {0, dNady[[a]]}, {dNady[[a]],  dNadx[[a]]}}  ,{a,nnode}];
    Do[ R[[a]] += dV*(Transpose[B[[a]]].Estiff.(getUStrain0[e,xxG][[1;;3]] )) - dV*(Transpose[B[[a]]].(getUStress0[e,xxG][[1;;3]] )) +  dV*Na[[a]]*bodyforce, {a,nnode}  ]
    ;](*iG RHS*);
   (*  contributions to the RHS from  tractions via user's routine getUTraction *)
     For[  edge = 1, edge <= 4, edge++,
     aList = { {1, 2, 5, 9, 13, 17, 21} , {2, 3, 6, 10, 14, 18,  22}, {3, 4, 7, 11, 15, 19, 23}, {4, 1, 8, 12, 16, 20, 24}}[[ edge]];
     {NbALL, dSALL} = getNadS[edge, xxe, maxGRHS];
      For[ iG = 1, iG <= maxG, iG++,
      {Nb, dS} =  {NbALL, dSALL} [[All,iG]];
       Do[  R[[  aList[[a]]   ]] +=    Nb[[ aList[[a]] ]]* getUTraction[e, edge]*dS ,{a,1, Length[aList]}];
      ] ;  (* for iG on the edge loop *);
    ];  (* next edge *)
   KK = flattenBlockMatrix[allKK]; allR = Flatten[R];
   Kcu = KK[[9 ;; 60, 1 ;; 8]];   Kcc = KK[[9 ;; 60, 9 ;; 60]];
   Rc = allR[[9 ;; 60]];
   cc = Inverse[Kcc].(Rc - Kcu.Flatten[uue]);
   uu = Partition[Flatten[Append[uue, cc]], 2];
   outEl={};
   For[iG = 1, iG <= maxG*maxG, iG++,
   {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
    xxG = Na[[1 ;; 4]].xxe;
    xxG =  Na[[1 ;; 4]]. xxe ;
    uuG =  Na[[1 ;; 4]]. uue;
    For[a = 1, a <= nnode, a++,
     B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  };];
    epsilon =  Sum[B[[a]].uu[[a]], {a, 1, nnode  }  ];
    stress =  Estiff.(epsilon - getUStrain0[e,xxG] ) +  getUStress0[e,xxG];
       AppendTo[ outEl , ({xxG , uuG, epsilon , stress} // Flatten )   ];
      ]; (*iG*)
   outEl
];


End[]
EndPackage[ ];
$Context = "FEM`Plane10FEexotic`";


Print[ Style["You are in the context FEM`Plane10FEexotic` with CAX elements ",Bold] ];
Print[ Style["It provides the following functions:",Bold],"
		 getNshape4ddHE, getStiffHE, postProcessHE 
 "];
