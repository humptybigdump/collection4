(* ::Package:: *)

(*    By A. Niemunis and I. Melikayeva K. Staszewska 2013 -2020      *)

BeginPackage["FEM`Plane10FE`",{"FEM`Plane10BasicTools`","FEM`Plane10U`","FEM`Plane10xi`"} ]

getxxGPs::usage = "Syntax: getxxGPs[edge, xxe, maxG] returns the global cartesian coordinates of all GPs at the edge as a list of pairs {xGlob,yGlob} 
                  Internally it uses   getAllGPs[maxG,  edge]  to get first the dimensionless coordinates 
                 The module belongs to Package Plane10FE. ";

getNormalVector::usage = "Syntax: getNormalVector[edge, xxe, maxG] returns vectors normal to the edge at all GPs of this edge as a list of pairs {nx,ny} in global coords.
                   Internally it uses   getAllGPs[maxG,  edge]  to get first the dimensionless coordinates 
               The module belongs to Package Plane10FE.";

getCartD::usage = "Syntax {Na, dNadx, dNady, dV}  =  getCartD[xx_, maxG_ ,  OptionsPattern[] ] returns  shape functions and their cartesian derivatives \n
		with respect to x and y for CPE4 element. The returned structure  {Na, dNadx, dNady, dV}  consists of
		lists of values for all GP (of length maxG^2 or corresponding to the number of GP in element).  
        The default option is  verbose -> False. This prevents some printing of intermediate results.
        The module belongs to Package Plane10FE.    ";

getNadS::usage = "Syntax:  {Na, dS} = getNadS[edge_, xx_, maxG_]  given the edge and  nodal coordinates  this surface integration returns:  {Na, dS}  with \n
		Na = a list of all shape functions for all GPs on the edge (dimensions of Nb are [maxG,4] or [maxG,8])
		dS = a list of dS for each Guass point, i.e. the dimension of dS is maxG.
        The module belongs to Package Plane10FE.";




getStiffSRI::usage = "Syntax =  getStiffSRI[e_, nodeDofsList_, xxe_,   {maxG_,  maxGredu_, maxGRHS_} ,  OptionsPattern[] ]
		returns  {allKK//flattenBlockMatrix, allR } i.e. the two dimensional stiffness matrix of the element and the RHS vector for a plane strain element.
         It is called from calculateGlobalMatrices.  
		This routine uses SRI = selectively red. plane strain vol. stiff 1GP. dev. stiff. 4GP
		initial stress strain, body forces, various integration accuraciesfor Kstiff and RHS are possible. 
        The default option is  verbose -> False. This prevents some printing of intermediate results.   
        The module belongs to Package Plane10FE. ";

getStiffSRICAX::usage = "Syntax =  getStiffSRICAX[e_, nodeDofsList_, xxe_,   {maxG_,  maxGredu_, maxGRHS_} ,  OptionsPattern[] ]
		returns  {allKK//flattenBlockMatrix, allR } i.e. the two dimensional stiffness matrix of the element and the RHS vector an axisymmetric strain element.
          It is called from calculateGlobalMatrices. 
		This routine uses SRI = selectively red. plane strain vol. stiff 1GP. dev. stiff. 4GP
		initial stress strain, body forces, various integration accuracies for Kstiff and RHS are possible 
          The default option is  verbose -> False. This prevents some printing of intermediate results.    
        The module belongs to Package Plane10FE. ";


getStiffR::usage = "Syntax =  getStiffR[e_, nodeDofsList_, xxe_,   {maxG_,  maxGredu_, maxGRHS_}, stabilFactor_:0.05]
		returns  {allKK , allR } i.e. the two dimensional stiffness matrix of the element and the RHS vector.
		This routine uses  RI = reduced plane strain vol. stiff 1GP. dev. stiff. 4GP
		initial stress strain, body forces, various integration accuracies
		for Kstiff and RHS are possible.
        The module belongs to Package Plane10FE.";

getStiffEAS::usage = "Syntax =  getStiffEAS[e_, nodeDofsList_, xxe_,   {maxG_,  maxGredu_, maxGRHS_}, maxE_:4]
		returns  {allKK , allR } i.e. the two dimensional stiffness matrix of the element and the RHS vector.
        It is called from calculateGlobalMatrices. 
		This routine uses enhanced strain with maxE components. Plane strain elastic stiffness  is used.
		Various integration accuracies   for Kstiff and RHS are possible.
		Initial strain is implemented by call to user's  getUStrain0[e,xxG]
		Initial stress is implemented by call to user's   getUStress0[e,xxG].
        The module belongs to Package Plane10FE.";

getStiffP::usage = "Syntax =  getStiffP[e_,nodeDofsList_,xxe_,{maxG_,  maxGredu_, maxGRHS_},     OptionsPattern[] ]
		returns  {allKK , allR } i.e. the two dimensional stiffness matrix of the element and the RHS vector.
        It is called from calculateGlobalMatrices. 
		This routine uses  gradient of the pore pressure (no displacements, no consolidation)
		The seepage tensor is obtained by call to the user's  getUSeepageTensor[e,  (Plus @@ xxe)/nnode , pp  ]
		so that  Seepage properties are  evaluated at gravity centre of the element.
		The returned vector  allR  contains  RHS (only zeroes  possible i.e. only impermaeable boundary)
        The default option is 
              verbose -> False. This prevents some printing of intermediate results.  
              oldSoluP  -> 0 mean pore pressure in element from old calculation 
              (needed to evaluate partial saturation for reduced permeability or for expansion of air bubbles )  
        The module belongs to Package Plane10FE. ";

postProcessCPE::usage = "Syntax:    outEl = postProcessCPE[e_,  uue_ , xxe_, {maxG_,  maxGredu_, maxGRHS_}]
		for  element  e  of type CPE (plane strain)  returns a list of maxG*maxG records.  
			Each line in  outEl corresponds to a single GP and contains:  
-----------------
        for plane strain: {x,y,ux,uy,epsxx,epsyy,gammaxy,sigxx,sigyy,sigxy} = 10 components 
--- ---------------------
		namely: position, displacement, strain ,stress at the GP (strain and stress have 3 components).
		The list of element displacements is uue and the list of nodal coordinates is xxe.
		The returned matrix outEl is a list of nGP such records wherein nGP is the number of GP in the current element.
        The module belongs to Package Plane10FE.";

postProcessCAX::usage = "Syntax:    outEl = postProcessCPE[e_,  uue_ , xxe_, {maxG_,  maxGredu_, maxGRHS_}]
		for  element  e  of type CAX (axisymmetrical)  returns a list of maxG*maxG records.
		Each line in  outEl corresponds to a single GP and contains:  
-----------------
        for axisyxmmetry: {r,z,ur,uz,epsrr,epstt,epszz,gammarz,sigrr,sigtt,sigzz,sigrz} = 12 components . 
-----------------
		namely: position, displacement, strain stress at the GP (strain and stress have 4 components). 
		The list of element displacements is uue and the list of nodal coordinates is xxe.
		The returned matrix outEl is a list of nGP such records wherein nGP is the number of GP in the current element.
        The module belongs to Package Plane10FE.";

postProcessEAS::usage = "Syntax  outEL =  postProcessEAS[e_, uue_, xxe_, {maxG_,  maxGredu_, maxGRHS_}, maxE_:4]
		for  element  e  of type EAS (enhanced assumed plane strain)  returns a list of maxG*maxG records each containing
		({xxG, uuG, epsilon , stress} // Flatten )  namely: position, displacement, strain stress. All stresses are identical.
		The list of element displacements is uue and the list of nodal coordinates is xxe.
		maxE is the number of enhanced strain components.
		The returned matrix outEl is the list of nGP such records wherein nGP = maxG * maxG is the number of GP in the current element.
        The module belongs to Package Plane10FE.";

postProcessCPEP::usage = "Syntax:   outEl = postProcessCPEP[e_,  ppe_ ,  xxe_, {maxG_,  maxGredu_, maxGRHS_},, OptionsPattern[]] for each GP of  a
		given a  CPEP  element  number e  (stationary water flow) returns a list    
-----------------
         { {x,y,wx,wy,pp}, {},{}  }
----------------    
		 with the  coordinates of the  GP  its seepage velocity the excess pore pressure 
         for each GP in the element. There are nGP = maxGredu*maxGredu   GPs in the element.  
    	The input is 
         e = the element number 
         ppee =    pore pressures at element nodes 
         xxe =    coordinates of nodes of the element 
        The default option   verbose -> False  prevents  printing of intermediate results.  
        The module belongs to Package Plane10FE.
";

getSoluAtNode::usage = "Syntax:  {ux,uy} = getSoluAtNode[a_, mesh_ , solu_ ]
		given a node number a the function returns its displacement from the solution vector UglobSol  considered as a global variable.
		UglobSol[[a]] will not work if there are removed  reduNodes  smaller than a.
        The module belongs to Package Plane10FE.";


(* ============================================== executables are private ==================================================================================== *)
Begin["`Private`"]
 
getxxGPs[edge_, xxe_, maxG_] := Module[{allGP,xis,nnode,x,y,xxGPs},
nnode= Length[xxe]; (* number of nodes in element *)
allGP = Array[{{0, 0}, 0}&, maxG]; allGP =  getAllGPs[maxG,  edge]; (* local coords. xi,eta and weights for all GPs at the edge *)
xis=allGP[[All,1]] ; (* local coords. {xi,eta} for all GPs at the edge *)
If[ nnode == 4,  {x ,y} = Map[Sum[getNshape4[i, #] *xxe[[i]], {i, 1, 4}] &, xis]//Transpose ];(* global coords. of all GPs at the edge *)
If[ nnode == 8,  {x ,y} = Map[Sum[getNshape8[i, #] *xxe[[i]], {i, 1, 8}] &, xis]//Transpose ];
xxGPs={x ,y}//Transpose
];


getNormalVector[edge_, xxe_, maxG_] := Module[{nnode,allGP,iG,aList,xis,Na,dNadxi,dNadeta,xi,eta,weightGP,dNbdxi,dNbdeta,
vtx,vty,normals},
nnode= Length[xxe]; (* number of nodes in element *)
Na = Array[0&, maxG]; dNadxi = Array[0&, maxG]; dNadeta = Array[0&, maxG];
If[nnode == 4,   aList = { {1, 2} , {2, 3}, {3, 4}, {4, 1}}[[edge]] ]; (* list of node numbers at edge *)
If[nnode >=  8,   aList = { {1, 5, 2} , {2, 6, 3}, {3, 7, 4}, {4, 8, 1}}[[edge]]  ];
allGP = Array[{{0, 0}, 0}&, maxG]; allGP =  getAllGPs[maxG,  edge]; (* local coords. xi,eta and weights for all GPs at the edge *)
xis=allGP[[All,1]] ; (* local coords. {xi,eta} for all GPs at the edge *)

(* vector tangent to shape fun *)
If[ edge == 1 || edge == 3 ,
If[ nnode == 4,  {vtx,vty} = Map[Sum[getNshape4dd[#[[1]],#[[2]]][[2,i]]*xxe[[i]], {i,1,4}] &, xis]//Transpose  ; If[  edge == 3  ,   {vtx,vty}=-{vtx,vty} ] ];
If[ nnode == 8,  {vtx ,vty} = Map[Sum[getNshape8dd[#[[1]],#[[2]]][[2,i]] *xxe[[i]], {i,1,8}] &, xis]//Transpose  ; If[  edge == 3  ,   {vtx,vty}=-{vtx,vty} ]];
];
If[ edge == 2 || edge == 4 ,
If[ nnode == 4,  {vtx,vty} = Map[Sum[getNshape4dd[#[[1]],#[[2]]][[3,i]]*xxe[[i]], {i,1,4}] &, xis]//Transpose  ; If[  edge == 4  ,   {vtx,vty}=-{vtx,vty} ] ];
If[ nnode == 8,  {vtx,vty} = Map[Sum[getNshape8dd[#[[1]],#[[2]]][[3,i]]*xxe[[i]], {i,1,8}] &, xis]//Transpose  ; If[  edge == 4  ,   {vtx,vty}=-{vtx,vty} ]];
];

normals=({vtx,vty}//Transpose).{{0,-1},{1,0}};

Normalize/@normals
] ;


Options[getCartD]  = {verbose -> False};
getCartD[xx_, maxG_ ,  OptionsPattern[] ] := Module[  {nnode,xi, eta, x, y, Na, dNadxi, dNadeta, dxdxi, dydxi, dxdeta, dydeta,
    jacobian, detJacobian, dxidx, dxidy, detadx, detady, dNadx, dNady,  dV, weightGP, allGP , iG , maxG2,oV},
   oV = OptionValue[verbose] ;
   nnode= Length[xx];
   {x, y} = Transpose[xx]   ;
   
   If[ MemberQ[ {3,6}, nnode],   allGP =  getAllGPsForTriangle[maxG] ];  (* new Dec. 2020 *)
   If[ MemberQ[ {4,8,9},nnode],   allGP =  getAllGPs[maxG] ]; 
   If[ MemberQ[ {3,4,6,8,9},nnode],   Null, Print["getCartD error: cannot create allGP for nnode =" , nnode]; Abort[]]; 
   
   maxG2 = Length[allGP]; 
    If[ oV, Print["in getCartD maxG=",maxG, " nnode=", nnode,  " maxG2= ", maxG2  ]];   
   
   Na = Array[0&, maxG2];    dNadx = Array[0&, maxG2];    dNady = Array[0&, maxG2];   dV = Array[0&, maxG2];
    
   For[iG = 1, iG <= maxG2, iG++,
      {{xi, eta}, weightGP} = allGP[[iG]] ;
      If[nnode==3 && maxG <=6 , {Na[[iG]], dNadxi, dNadeta} =  getNshape3dd[xi, eta ] ];
      If[nnode==4 && maxG <=6 , {Na[[iG]], dNadxi, dNadeta} =  getNshape4dd[xi, eta ] ];
      If[nnode==4 && maxG > 6, {Na[[iG]], dNadxi, dNadeta} = (getNshape4ddHE[ xi, eta ]) ];  (* all 30  Na functions for hierarchic element *)
      If[nnode==6  && maxG <=6 , {Na[[iG]], dNadxi, dNadeta} =  getNshape6dd[xi, eta ] ];
      If[nnode==8, {Na[[iG]], dNadxi, dNadeta} =  getNshape8dd[xi, eta ] ];
      If[nnode==9, {Na[[iG]], dNadxi, dNadeta} =  getNshape9dd[xi, eta ] ];
      dxdxi = dNadxi[[1;;nnode]].x;   dydxi = dNadxi[[1;;nnode]].y;       (* sum over all nodes a *)
      dxdeta = dNadeta[[1;;nnode]].x; dydeta = dNadeta[[1;;nnode]].y;     (* works for hierarchical but not sub/superparametric elements *)
      jacobian = {{dxdxi, dydxi}, {dxdeta, dydeta}};  (* mind the transposition   J_ai = dx_i /dxi_a*)
      detJacobian = Det[jacobian];
      {{dxidx, detadx}, {dxidy,    detady}} = {{dydeta, -dydxi}, {-dxdeta, dxdxi}}/  detJacobian;   (*   derivative  d xi / d x  *)
      dNadx[[iG]] =  dNadxi*dxidx + dNadeta*detadx;
      dNady[[iG]] =  dNadxi*dxidy + dNadeta*detady;
      dV[[iG]] = weightGP*detJacobian;
    ];         (* for sub/superparametric elements would be better to return { Na, dV , Inverse[jacobian]}
                   and calc. outside   {dNadx, dNady}  =   iJ.Transpose[ {dNadxi, dNadeta} ] //Transpose   *)
    If[ 1 < 0  && oV, Print["leaving getCartD  {Na, dNadx, dNady, dV} = ",{Na, dNadx, dNady, dV}  ]];                 
   {Na, dNadx, dNady, dV}  (* iG is the second index in the output matrix *)
   ];


getNadS[edge_, xx_, maxG_] := Module[{nnode,xi, eta, x, y, Na, dNadxi, dNadeta, dxdxi, dydxi, dxdeta, dydeta,
   dxidx, dxidy, detadx, detady,  dS, weightGP  , aList, allGP ,  dNbdxi, dNbdeta, iG},
  nnode= Length[xx];
  allGP = Array[{{0, 0}, 0}&, maxG];
  Na = Array[0&, maxG]; dNadxi = Array[0&, maxG]; dNadeta = Array[0&, maxG];
  dS = Array[0&, maxG];
  If[Length[xx] == 4,   aList = { {1, 2} , {2, 3}, {3, 4}, {4, 1}}[[edge]] ];
  If[Length[xx] >=  8,   aList = { {1, 5, 2} , {2, 6, 3}, {3, 7, 4}, {4, 8, 1}}[[edge]]  ];
   {x , y } = (   Part[xx , #] & /@ aList ) // Transpose ;  (* coordinates of side nodes *)
  allGP =  getAllGPs[maxG,  edge];
  For[iG = 1, iG <= maxG, iG++,
      {{xi, eta}, weightGP} =  allGP[[iG]];
       If[nnode == 4 && maxG <= 6, {Na[[iG]], dNadxi[[iG]], dNadeta[[iG]]} = (getNshape4dd[ xi, eta ]) ];  (* all 4 Na functions *)
       If[nnode == 4 && maxG > 6, {Na[[iG]], dNadxi[[iG]], dNadeta[[iG]]} = (getNshape4ddHE[ xi, eta ]) ];  (* all 30  Na functions for hierarchic element *)
       If[nnode == 8, {Na[[iG]], dNadxi[[iG]], dNadeta[[iG]]} = (getNshape8dd[ xi, eta ]) ];
       If[nnode == 9, {Na[[iG]], dNadxi[[iG]], dNadeta[[iG]]} = (getNshape9dd[ xi, eta ]) ];
       { dNbdxi, dNbdeta} = ({dNadxi[[iG]] , dNadeta[[iG]]} [[All, #]]& /@   aList) // Transpose;  (* only 2 or 3  Nb functions from the edge*)
       dxdxi = dNbdxi.x;   dydxi = dNbdxi.y;
       dxdeta = dNbdeta.x; dydeta = dNbdeta.y;
   If[ edge == 1 || edge == 3 ,   dS[[iG]] = Sqrt[dxdxi*dxdxi + dydxi * dydxi] *weightGP    ];
   If[ edge == 2 || edge == 4 ,   dS[[iG]] = Sqrt[dxdeta*dxdeta + dydeta* dydeta] *weightGP ];
   ];
  {Na, dS}  (*   Na[[iG, a]], dS[[iG]], iG=1,2,3  and a = 1,2,...9 *)
    ] ;


Options[getStiffSRI]  = {verbose -> False};
getStiffSRI[e_, nodeDofsList_, xxe_,  {maxG_,  maxGredu_, maxGRHS_},  OptionsPattern[]] :=
    Module[{xxG,  bodyforce, Estiff, a, b, Na, dNadx, dNady, dV, B,
    allR, iG, i, allKK, nnode, EstiffVol, EstiffDev, maxG1, edge,  Nb, dS, aList,
    Rtr,  NaALLR, dNadxALLR, dNadyALLR, dVAllR, NaALL,  dNadxALL, dNadyALL, dVAll, NbALL, dSALL, aux, aux1, aux2,oV,normal,xxGP,xxGPs,
    traction},
    oV = OptionValue[verbose] ;
   nnode = Length[xxe];
   B = Array[0 &, nnode];
   allKK=Table[Table[0,{k,1,nodeDofsList[[a]]},{l,1,nodeDofsList[[b]]}] , {a,1,nnode},{b,1, nnode}];
   allR=Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];
   Rtr = Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];
   bodyforce = getUBodyForce[e,  (Plus @@ xxe)/nnode  ];  (* evaluate body force at gravity centre of the element *)
   Estiff = getUElasticPlaneStrainStiffness[e,  (Plus @@ xxe)/nnode] ;
   If[Dimensions[Estiff] != {3,3}, Print["strange dimensions of Estiff=",Estiff ]; Abort[] ];
   EstiffVol = Outer[Times, (Estiff.{1, 1, 0}), {1, 1, 0}]/2.0;
   If[Dimensions[EstiffVol] != {3,3}, Print["strange dimensions of EstiffVol=",EstiffVol ]; Abort[] ];
   EstiffDev = Estiff - EstiffVol;  (* split el. stiffness *)
  (*    allKK with EstiffDev from surface integration over all GP     *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];  (* all results  like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)
    If[oV, Print["before iG loop integrating stiffness from EstiffDev from CPE"]];
   For[iG = 1, iG <= maxG*maxG, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  } , {a,nnode}];
      If[Dimensions[B[[1]]] != {3,2},  Print[" B\[LeftDoubleBracket]1\[RightDoubleBracket] =",   B[[1,All,All ]]]; Abort[]];
     Do[  allKK[[ a, b]] +=   dV *Transpose[ B[[a]]   ].EstiffDev. B[[b]], {a, nnode},{b,nnode}];
     ]; (*iG*)
   (*allKK with EstiffVol from surface integration over reduced GP *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxGredu];  (* all results  like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)

  If[oV, Print["before iG loop integrating stiffness from EstiffVol from CPE"]];
  For[iG = 1, iG <= maxGredu*maxGredu, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  } , {a,nnode}];
     Do[  allKK[[ a, b]] +=   dV *Transpose[ B[[a]]   ].EstiffVol. B[[b]], {a,nnode},{b,nnode}] ;
     ]; (*iG*)
   (* surface integration of RHS from bodyforces initial strain and initial stress over maxGRHS*maxGRHS GP  *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxGRHS];  (* all results  like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)
   If[oV, Print["before iG loop integrating RHS from bodyforces in CPE"]];
    For[iG = 1, iG <= maxGRHS*maxGRHS, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
      xxG =  Na. xxe;
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  } , {a,nnode}];
      Do[  allR[[a]] +=    dV*(Transpose[B[[a]]].Estiff.    getUStrain0[e,xxG]) -
                         dV*(Transpose[B[[a]]]. getUStress0[e,xxG]) + dV*Na[[a]]* bodyforce, {a,nnode}];
     ]; (*iG*)
   (*   integration of traction  over edges. Traction is constant over the edge and obtained from user's routine getUTraction  *)
   For[  edge = 1, edge <= 4, edge++,
    If[Length[xxe] == 4,   aList = { {1, 2} , {2, 3}, {3, 4}, {4, 1}}[[edge]] ];
    If[Length[xxe] >=  8,   aList = { {1, 5, 2} , {2, 6, 3}, {3, 7, 4}, {4, 8, 1}}[[edge]]  ];
     {NbALL, dSALL} = getNadS[edge, xxe, maxGRHS];
     xxGPs=getxxGPs[edge,xxe,maxGRHS] ; (* glob. coords. of all GPs at edge *)
      For[ iG = 1, iG <= maxGRHS, iG++,
      {Nb, dS} = {NbALL, dSALL}[[All,iG]];
      normal= getNormalVector[edge, xxe, maxGRHS][[iG]]; (* vector normal to the edge at iGP *)
       traction={0,0};
       traction = getUTraction[e,edge,xxGPs[[iG]],normal];
       For[a = 1 , a <= Length[aList], a++, (* aList=local node numbers *)
       If[traction!={0,0} , Rtr[[  aList[[a]]   ]] +=    Nb[[   aList[[a]]  ]]* traction *dS ;];
        ]; (* a *);
      ] ;  (* for iG on the edge loop *);
    ];  (* for edge loop *) ;
   allR = Flatten[allR + Rtr];
   {allKK//flattenBlockMatrix, allR }
];


 Options[getStiffSRICAX]  = {verbose -> False};
 getStiffSRICAX[e_, nodeDofsList_, xxe_,  {maxG_,  maxGredu_, maxGRHS_},  OptionsPattern[] ] :=
    Module[{xxG, rG, bodyforce, Estiff, a, b, Na, dNadx, dNady, dV, B,
    allR, iG, i, allKK, nnode, EstiffVol, EstiffDev, maxG1, edge,  Nb, dS, aList,
    Rtr,  NaALLR, dNadxALLR, dNadyALLR, dVAllR, NaALL,  dNadxALL, dNadyALL, dVAll, NbALL, dSALL, aux, aux1, aux2,oV,xxGPs,normal,traction},
   oV = OptionValue[verbose] ;
   nnode = Length[xxe];
   (*zero matrices*)
   B = Array[0 &, nnode];
   (*
   Do[  If[nodeDofsList[[a]] \[NotEqual] 2 , Print["Warning: suspicious nodeDofsList[[ ", a, " ]] =" nodeDofsList[[a]];  Abort[]; ],  {a,1,nnode}];
   *)
   allKK=Table[Table[0,{k,1,nodeDofsList[[a]]},{l,1,nodeDofsList[[b]]}] , {a,1,nnode},{b,1, nnode}];
   allR=Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];  
   Rtr = Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];
   
   bodyforce = getUBodyForce[e,  (Plus @@ xxe)/nnode  ];  (* evaluate body force at gravity centre of the element *)
   Estiff = getUElasticCAXStiffness[e,  (Plus @@ xxe)/nnode] ;
   If[Dimensions[Estiff] != {4,4}, Print["strange dimensions of Estiff=",Estiff ]; Abort[] ];
   EstiffVol = Outer[Times, (Estiff.{1, 1, 1, 0}), {1, 1, 1, 0}]/3.0;
   If[Dimensions[EstiffVol] != {4,4}, Print["strange EstiffVol=",EstiffVol ]; Abort[] ];
   EstiffDev = Estiff - EstiffVol;  (* split el. stiffness *)
  (*    allKK with EstiffDev from surface integration over all GP     *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];  (* all results  are matrices like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)

   If[oV, Print["before iG loop integrating stiffness from EstiffDev from CAX"]];
    For[iG = 1, iG <= maxG*maxG, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     xxG =  Na.xxe; rG= xxG[[1]]; 
      If[oV, Print["iG =", iG ,  " xxG=", xxG]];
     If[Dimensions[EstiffDev] != {4,4}, Print["strange EstiffDev=",EstiffDev ];Abort[] ];
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {Na[[a]]/rG ,0 }, {0, dNady[[a]]}, { dNady[[a]], dNadx[[a]]} } , {a,nnode}];
     If[Dimensions[B[[1]]] != {4,2},  Print["strange CAX  B\[LeftDoubleBracket]1\[RightDoubleBracket] =",   B[[1,All,All ]]]; Abort[]];

     Do[  allKK[[a, b]] +=  2*Pi*rG*dV *Transpose[ B[[a]] ]. EstiffDev. B[[b]]
        , {a, nnode},{b,nnode}];
     ]; (*iG*)
   (*allKK with EstiffVol from surface integration over reduced GP *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxGredu];  (* all results  like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)

   If[oV, Print["before iG loop integrating stiffness from EstiffVol from CAX"]];
  For[iG = 1, iG <= maxGredu*maxGredu, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     xxG =  Na.xxe; rG =xxG[[1]]; 
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {Na[[a]]/rG ,0 }, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  } , {a,nnode}];
     Do[  allKK[[ a, b]] +=   2*Pi*rG dV *Transpose[ B[[a]]   ].EstiffVol. B[[b]], {a,nnode},{b,nnode}] ;
     ]; (*iG*)
   (* surface integration of RHS from bodyforces initial strain and initial stress over maxGRHS*maxGRHS GP  *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxGRHS];  (* all results  like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)
  If[oV, Print["before iG loop with vol. integrating of RHS from bodyforces and initial stress/strain in CAX"]];
     For[iG = 1, iG <= maxGRHS*maxGRHS, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
      xxG =  Na. xxe; rG =  xxG[[1]]; 
     Do[ B[[a]] = {  {dNadx[[a]], 0},  {Na[[a]]/rG ,0 }, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  } 
          ,{a,nnode}];

     Do[  allR[[a]] +=  2*Pi*rG  * dV*(Transpose[B[[a]]].Estiff. getUStrain0[e,xxG]  ) -
                           2*Pi*rG * dV*(Transpose[B[[a]]]. getUStress0[e,xxG]  ) 
                           + 2*Pi*rG *dV*Na[[a]]* bodyforce  
                           ,{a,nnode}];
     ]; (*iG*)
   (*   integration of traction  over edges. Traction is constant over the edge and obtained from user's routine getUTraction  *)
   If[oV, Print["before iG loop integrating RHS from tractions in CAX"]];
     For[  edge = 1, edge <= 4, edge++,
    If[Length[xxe] == 4,   aList = { {1, 2} , {2, 3}, {3, 4}, {4, 1}}[[edge]] ];
    If[Length[xxe] >=  8,   aList = { {1, 5, 2} , {2, 6, 3}, {3, 7, 4}, {4, 8, 1}}[[edge]]  ];
     {NbALL, dSALL} = getNadS[edge, xxe, maxGRHS];
      xxGPs=getxxGPs[edge,xxe,maxGRHS] ; (* glob. coords. of all GPs at edge *)
      For[ iG = 1, iG <= maxGRHS, iG++,
      {Nb, dS} = {NbALL, dSALL}[[All,iG]];
       If[oV, Print["edge=",edge, " iG=",iG, " Nb=", Nb, " dS=", dS]];
       xxG =  Nb. xxe;   (* Nb\[LeftDoubleBracket]iG, a\[RightDoubleBracket] are the shape functions of ALL element nodes, not just ones on the face of interest *)
       normal= getNormalVector[edge, xxe, maxGRHS][[iG]]; (* vector normal to the edge at iGP *)
       traction={0,0};
       traction = getUTraction[e,edge,xxGPs[[iG]],normal];   
       For[a = 1 , a <= Length[aList], a++,
        Rtr[[  aList[[a]]   ]] +=    Nb[[ aList[[a]] ]]* traction* dS * 2*Pi*xxG[[1]];
        ]; (* a *);
      ] ;  (* for iG on the edge loop *);
    ];  (* for edge loop *) ;
   allR = Flatten[allR + Rtr];
   {allKK//flattenBlockMatrix, allR }
];


getStiffR[e_, nodeDofsList_, xxe_,  {maxG_,  maxGredu_, maxGRHS_}, stabilFactor_:0.05 ] :=
  Module[{xxG,   bodyforce, Estiff, a, b, Na, dNadx, dNady, dV, B,
    Bst, g, hs = {1, -1, 1, -1, 0, 0, 0, 0, 0},    allR, iG, i, allKK,  allKKst, nnode,
    Estiffst, edge, Nb, dS,  aList, Rtr,  dSALL,    NaALL, dNadxALL, dNadyALL, dVAll,h,xxGPs,normal,traction},
    nnode = Length[xxe];
    h = hs[[ 1;;nnode ]];
    B = Array[0 &, {nnode, 3, 2}];
    Bst = Array[0 &, {nnode, 2, 2}];
    allKK=Table[Table[0,{k,1,nodeDofsList[[a]]},{l,1,nodeDofsList[[b]]}] , {a,1,nnode},{b,1, nnode}];
    allR=Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];
    allKKst=Table[Table[0,{k,1,nodeDofsList[[a]]},{l,1,nodeDofsList[[b]]}] , {a,1,nnode},{b,1, nnode}];
    Rtr=Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];

    bodyforce = getUBodyForce[e,  (Plus @@ xxe)/nnode  ];  (* evaluate body force at gravity centre of the element *)
    Estiff = getUElasticPlaneStrainStiffness[e,  (Plus @@ xxe)/nnode ] ;
  (*    allKK with Estif  calculated as  surface integration over all GPredu   *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxGredu];  (* all results  like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)
   For[iG = 1, iG <= maxGredu*maxGredu, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  } , {a,nnode}];
     Do[  allKK[[ a, b]] +=   dV *Transpose[ B[[a]]   ].Estiff. B[[b]], {a,nnode},{b,nnode}] ;
     ]; (*iG*)
  (* hourglass stabilization, see Belytschko book pp. 471 & 494 *)
   If[stabilFactor > 0,
   g =  0.25*(h - (h. xxe[[All,1]] )*dNadx - (h. xxe[[All,2]])*  dNady);
   Do[ Bst[[a]] = {{g[[a]], 0}, {0, g[[a]]} },{a,nnode}];
    Estiffst =  2*Estiff[[3,3]]* stabilFactor *{{1, 0}, {0, 1}};    (*  similar to Belytschko (8.7.14)  Emod = 2 * Estiff[[3,3]] *)
    Do[ allKKst[[ a, b]] +=  dV *Transpose[ Bst[[a]] ]. Estiffst . Bst[[b]] ,{a,nnode},{b,nnode}];
    ];
   (* contributions to RHS (=allR) from initial stress, initial strain and bodyforces*)
   {NaALL, dNadxALL, dNadyALL, dVAll} =    getCartD[xxe, maxGredu];
   For[iG = 1, iG <= maxGredu*maxGredu, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
    xxG =  Na. xxe;
    Do[ B[[a]] = {{dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]], dNadx[[a]]  }  },{a,nnode}];
    Do[ allR[[a]] += dV*(Transpose[B[[a]]].Estiff. (getUStrain0[e,xxG][[1;;3]])) -dV*(Transpose[B[[a]]].(getUStress0[e,xxG][[1;;3]]))+  dV*Na[[a]]* bodyforce, {a,nnode}];
    ]; (*iGR*)
   (* contributions to RHS (=allR)  from tractions calculated by user's routine getUTraction[e,edge] *)
   For[  edge = 1, edge <= 4, edge++,
    If[Length[xxe] == 4,   aList = { {1, 2} , {2, 3}, {3, 4}, {4, 1}}[[edge]] ];
    If[Length[xxe] >=  8,   aList = { {1, 5, 2} , {2, 6, 3}, {3, 7, 4}, {4, 8, 1}}[[edge]]  ];
    {NaALL, dSALL} = getNadS[edge, xxe, maxGRHS];
    xxGPs=getxxGPs[edge,xxe,maxGRHS] ; (* glob. coords. of all GPs at edge *)
    For[ iG = 1, iG <= maxGRHS, iG++,
      {Nb, dS} =   {NaALL, dSALL}[[All,iG]];
      normal= getNormalVector[edge, xxe, maxGRHS][[iG]]; (* vector normal to the edge at iGP *)
       traction={0,0};
       traction = getUTraction[e,edge,xxGPs[[iG]],normal];
       For[a = 1 , a <= Length[aList], a++, (* aList=local node numbers *)
       If[traction!={0,0} , Rtr[[  aList[[a]]   ]] +=    Nb[[   aList[[a]]  ]]* traction *dS ;];
        ]; (* a *);
      ] ;  (* for iG on the edge loop *);
    ];  (* next edge loop *) ;
   allR = Flatten[allR + Rtr];
   allKK = flattenBlockMatrix[allKKst + allKK];
   {allKK, allR }
];


getStiffEAS[e_, nodeDofsList_, xxe_, {maxG_,  maxGredu_, maxGRHS_}, maxE_:4] :=
  Module[{xxG,   bodyforce, Estiff, BB,   KK, DD, LL, Na, Ma, x, y, w,
    dNadx, dNady, dV0, dV,  allR, iG, i, allKK,
    nnode,   A, Ab, eps0, maxG1, edge,   Nb, dS, aList,
     Rtr, Rb, a,  allGP, NaALL, dNadxALL, dNadyALL, dVAll,
    NaALLR, dNadxALLR, dNadyALLR, dVAllR, NbALL, dSALL, auxXX, aux1XX,  aux2XX,
    xxGPs,normal,traction},

   nnode = Length[xxe];
  {Na, dNadx, dNady, dV0} =    getCartD[xxe, 1][[All,1]]; (*jacobian of shape in the middle *)
   DD = Array[0 &, {maxE, maxE}];
   LL = Array[0 &, {maxE, nnode*2}] ;
   KK = Array[0 &, { nnode*2,   nnode*2}] ;
    (* Rb = Array[{0, 0} &, nnode] ;   Rtr = Array[{0, 0} &, nnode] ;
    KK  = Table[Table[0,{k,1,nodeDofsList[[i]]},{l,1,nodeDofsList[[j]]}] , {i,1,nnode},{j,1, nnode}]; *)
   Rtr = Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];
   Rb  = Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];
   A   = Array[0 &, nnode *2 ] ;
   Ab =  Array[0 &, maxE  ] ;
 (* integrate stiffness to  Kstiff *)
   bodyforce = getUBodyForce[e,  (Plus @@ xxe)/nnode  ];  (* evaluate body force at gravity centre of the element *)
   Estiff = getUElasticPlaneStrainStiffness[ e,  (Plus @@ xxe)/nnode  ] ;
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];
   allGP =  getAllGPs[maxG] ;
   For[iG = 1, iG <= maxG*maxG, iG++,
    {Na, dNadx, dNady, dV} = {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
    xxG =  Na. xxe;
    BB =   {{dNadx[[1]], 0,   dNadx[[2]], 0, dNadx[[3]], 0,  dNadx[[4]], 0},
            {0, dNady[[1]], 0, dNady[[2]], 0, dNady[[3]], 0,  dNady[[4]]  },
            { dNady[[1]], dNadx[[1]] ,  dNady[[2]],   dNadx[[2]], dNady[[3]], dNadx[[3]], dNady[[4]], dNadx[[4 ]]  }};
    {{x, y}, w} = allGP[[iG]] ;
    If[maxE == 4,   Ma =  {{x, 0, 0, 0}, {0, y, 0, 0}, {0, 0, x, y} }   ]  ;  (*  4 enhancements  rows: e11,e22,g12  *)
    If[maxE == 7,   Ma  =  {{x, 0, 0, 0 , x* y, 0, 0}, {0, y, 0, 0, 0, x *y, 0}, {0,   0, x, y, 0 , 0, x *y} } ];
    If[maxE == 13,  Ma  =  {{x, 0, 0, 0 , x* y, 0, 0, x^2 Sign[x], 0, 0, y^2 Sign[y],  0, 0},
                               {0, y, 0, 0, 0, x *y, 0, 0, x^2 Sign[x], 0, 0, y^2 Sign[y], 0},
                               {0, 0, x, y, 0 , 0,   x *y, 0, 0, x^2 Sign[x], 0, 0, y^2 Sign[y]} } ];
    Ma *= (dV0/dV);
    KK +=  Transpose[BB].Estiff.BB *dV;
    DD += Transpose[Ma]. Estiff. Ma * dV;
    LL += Transpose[Ma].Estiff.BB *dV;  ] ; (* iG *)
    KK -= Transpose[LL].Inverse[DD].LL  ;            (* static condensation *)
   (* integration of contributions to the RHS (=allR) from initial strain stress and body forces  *)
   {NaALLR, dNadxALLR, dNadyALLR, dVAllR} =  getCartD[xxe, maxGRHS ];
   allGP =  getAllGPs[maxGRHS] ;
   For[iG = 1, iG <= maxGRHS*maxGRHS, iG++, (*  Print["iG=",iG];*)
    {Na, dNadx, dNady, dV} =  {NaALLR, dNadxALLR, dNadyALLR, dVAllR}[[All,iG]];
     xxG =  Na. xxe;
     BB =   {{dNadx[[1]], 0,   dNadx[[2]], 0, dNadx[[3]], 0,   dNadx[[4]], 0},
            {0, dNady[[1]], 0, dNady[[2]], 0, dNady[[3]], 0,  dNady[[4]]  },
            {dNady[[1]], dNadx[[1]], dNady[[2]],  dNadx[[2]], dNady[[3]], dNadx[[3]], dNady[[4]], dNadx[[4 ]]  }};
    {{x, y}, w} = allGP[[iG]] ;
    If[maxE == 4,   Ma =  {{x, 0, 0, 0}, {0, y, 0, 0}, {0, 0, x, y} }   ]  ;  (*  4 enhancements  rows: e11,e22,g12  *)
    If[maxE == 7,  Ma  =  {{x, 0, 0, 0 , x* y, 0, 0}, {0, y, 0, 0, 0, x *y, 0}, {0,   0, x, y, 0 , 0, x *y} } ];
    If[maxE == 13,  Ma  =  {{x, 0, 0, 0 , x* y, 0, 0, x^2 Sign[x], 0, 0, y^2 Sign[y], 0, 0},
                            {0, y, 0, 0, 0, x *y, 0, 0, x^2 Sign[x], 0, 0, y^2 Sign[y], 0},
                             {0, 0, x, y, 0 , 0,  x *y, 0, 0, x^2 Sign[x], 0, 0, y^2 Sign[y]} } ];
    Ma *= (dV0/dV);
    A += Transpose[BB]. Estiff. ( getUStrain0[e,xxG][[1;;3]] )*dV -  dV*Transpose[BB]. (getUStress0[e,xxG][[1;;3]] ) ;
    Ab +=  Transpose[Ma]. Estiff.(getUStrain0[e,xxG][[1;;3]] )*dV - dV*Transpose[Ma]. (getUStress0[e,xxG][[1;;3]] ) ;
    Do[ Rb[[a]] +=  dV*Na[[a]]* bodyforce, {a,nnode}];
    ] ; (* iGR *)
   A -=  Transpose[LL].Inverse[DD].Ab;                 (* static condensation *)
   (* integration of contributions to the RHS (=allR) from user's routine getUTraction *)
   For[  edge = 1, edge <= 4, edge++,
     aList = { {1, 2} , {2, 3}, {3, 4}, {4, 1}}[[edge]];
     {NbALL, dSALL} = getNadS[edge, xxe, maxGRHS];
     xxGPs = getxxGPs[edge,xxe,maxGRHS] ; (* glob. coords. of all GPs at edge *)
      For[ iG = 1, iG <= maxGRHS, iG++,
      {Nb, dS} =   {NbALL, dSALL} [[All,iG]];
      normal = getNormalVector[edge, xxe, maxGRHS][[iG]]; (* vector normal to the edge at iGP *)
       traction={0,0};
       traction = getUTraction[e,edge,xxGPs[[iG]],normal];
       For[a = 1 , a <= Length[aList], a++, (* aList=local node numbers *)
       If[traction!={0,0} , Rtr[[  aList[[a]]   ]] +=    Nb[[   aList[[a]]  ]]* traction *dS ;];
        ]; (* a *);
      ] ;  (* for iG on the edge loop *);
    ];  (* for edge loop *) ;
   allR = Partition[A, 2] + Rtr + Rb;
   {KK  , allR //Flatten}
];


Options[getStiffP]  = {verbose -> False, oldSoluP ->  ppAvSymbolic }; (* ppAv is symbolic *)
getStiffP[e_,nodeDofsList_,xxe_,{maxG_,  maxGredu_, maxGRHS_} ,  OptionsPattern[] ]:=Module[
{nnode,NaALL, dNadxALL, dNadyALL, dVAll,EstiffWS,B,allKK,  iG,Na, dNadx, dNady, dV,allR,a,b, oV,maxG2 ,ppAv,U,W },
  oV = OptionValue[verbose] ; 
  ppAv =  OptionValue[oldSoluP] ;    (*  water head solution has been used  to determine the pp  in the calling routine  calculateGlobalMatrices[]  in the main file Plane10el.m *) 
   If[ oV, Print[ "inside getStiffP , {maxG,  maxGredu, maxGRHS} = " , {maxG,  maxGredu, maxGRHS} ] ];
    If[ oV, Print[ "oldSoluP  -> pp = " , ppAv ] ];
   nnode = Length[xxe];
   B = Array[0 &, {nnode,2}];
   allKK = Table[Table[0,{k,1,nodeDofsList[[a]]},{l,1,nodeDofsList[[b]]}] , {a,1,nnode},{b,1, nnode}];
   allR  = Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];
   EstiffWS=  getUSeepageTensor[e,  (Plus @@ xxe)/nnode , ppAv ];  (* evaluate Seepage properties possibly dependent on previous ppAv *) ;
  {U,W} =  getUwaterSource[e,  (Plus @@ xxe)/nnode , ppAv ];  (* evaluate contributions to LHS and RHS from source (depending on previous ppAv )  *) ;
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG, verbose -> oV];  
   If[ -1 < 0  && oV, Print["in getStiffP:   EstiffWS =", EstiffWS //MatrixForm,  "\n 
                              {NaALL, dNadxALL, dNadyALL, dVAll}  =  \n ",
                               {NaALL, dNadxALL, dNadyALL, dVAll} // MatrixForm ]];   
    maxG2 = Length[dVAll];  
  For[ iG=1, iG<= maxG2, iG++,  (*contributiond to nodal RHS and LHS from the iG *)
       Na = NaALL[[ iG ]]; 
       dNadx = dNadxALL[[ iG]];
       dNady = dNadyALL[[ iG]];  
       dV  = dVAll[[ iG]]; 
       Do[ allR[[a]] += Na[[a]] * W* dV  ,{a,1,nnode}];  
        Do[ B[[a]] = {dNadx[[a]], dNady[[a]] } , {a,nnode}];
         Do[  allKK[[ a, b]] +=   dV * B[[a]] .EstiffWS. B[[b]]    , {a, nnode},{b,nnode}];  
          Do[  allKK[[ a, b]] +=   dV * Na[[a]] *U* Na[[b]]    , {a, nnode},{b,nnode}];  
         ];
    If[ oV && e==1 ,  Print[ "leaving getStiffP  allKK = ", allKK//flattenBlockMatrix // MatrixForm  ]  ]; 
   {allKK//flattenBlockMatrix, allR//Flatten}
];


(*calculation and graphic presentation of stresses and strains in a single plane strain SRI- and RI-element*)
postProcessCPE[e_,  uue_ , xxe_, {maxG_,  maxGredu_, maxGRHS_}] :=
  Module[{nnode, xxG, Estiff, a, b, NaALL, dNadxALL, dNadyALL, dVAll,
          aux, Na, dNadx, dNady, dV, B, iG,   epsilon, stress, uuG,  eps0 ,outEl, maxG2 },
   nnode = Length[xxe];
   B = Array[0 &, nnode ];
   Estiff = getUElasticPlaneStrainStiffness[ e,  (Plus @@ xxe)/nnode ] ;
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];
   maxG2 = Length[dVAll]; 
    outEl = {};
   For[iG = 1, iG <= maxG2, iG++,
     {Na, dNadx, dNady, dV} = {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
      xxG =  Na. xxe ;    uuG =  Na. uue ;
    Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],  dNadx[[a]]  }  }  ,{a,nnode}];  (* a *)
    epsilon =  Sum[B[[a]].uue[[a]], {a, 1, nnode  }  ];
    stress =  Estiff.(epsilon - getUStrain0[e,xxG][[1;;3]] ) +  getUStress0[e,xxG][[1;;3]];
      AppendTo[  outEl, ({xxG, uuG, epsilon , stress} // Flatten )  ];
     ]; (*iG*)
       outEl
];


postProcessCAX[e_,  uue_ , xxe_, {maxG_,  maxGredu_, maxGRHS_}] :=
  Module[{nnode, xxG, Estiff, a, b, NaALL, dNadxALL, dNadyALL, dVAll,
          aux, Na, dNadx, dNady, dV, B, iG,   epsilon, stress, uuG,  eps0 ,outEl, maxG2 },
   nnode = Length[xxe];
   B = Array[0 &, nnode];
   Estiff = getUElasticCAXStiffness[e,  (Plus @@ xxe)/nnode] ;
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];
   maxG2 = Length[dVAll]; 
    outEl = {};
     For[iG = 1, iG <= maxG2, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     xxG =  Na.xxe;  uuG =  Na. uue ;
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {Na[[a]]/xxG[[1]],0 }, {0, dNady[[a]]}, { dNady[[a]], dNadx[[a]]} } , {a,nnode}]; (* a *)
     epsilon =  Sum[B[[a]].uue[[a]], {a, 1, nnode  }  ];
     stress =  Estiff.(epsilon - getUStrain0[e,xxG] ) +  getUStress0[e,xxG];
      AppendTo[  outEl, ({xxG, uuG, epsilon , stress} // Flatten )  ];
     ]; (*iG*)
      outEl
];


postProcessEAS[e_, uue_, xxe_, {maxG_,  maxGredu_, maxGRHS_}, maxE_:4] :=
  Module[{xxG,   Estiff, BB,   DD, LL, Na, Ma, x, y, w,  uuef,  uuG, dNadx, dNady, dV0, dV,  iG,  nnode,
            Ab, stress , epsilonalpha ,   NaALL,    dNadxALL, dNadyALL, dVAll, allGP, outEl},
   nnode = Length[xxe];
   allGP = Array[{{0, 0}, 0}, maxG];
   outEl = Array[{{0, 0}, {0, 0}, {0, 0, 0}, {0, 0, 0}} &,  maxG*maxG ]; (* to be filled out here and appended to output outside *)
    uuef = Flatten[uue];
   {Na, dNadx, dNady, dV0} = getCartD[xxe, 1] [[All,1]]; (*  jacobian of the shape in the middle *)
   DD = Array[0 &, {maxE, maxE}];
   LL = Array[0 &, {maxE, nnode*2}] ;
   Ab =  Array[0 &, maxE  ] ;
   Estiff = getUElasticPlaneStrainStiffness[e, (Plus @@ xxe)/nnode ] ;
   stress = {0, 0, 0};
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];
   allGP =  getAllGPs[maxG] ;
   For[iG = 1, iG <= maxG*maxG, iG++,  (*  Print["1st loop, iG=",  iG];  *)
    {Na, dNadx, dNady, dV} = {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
    xxG =  Na. xxe;   uuG = Na.uue;
    outEl[[iG, 1]] = xxG;
    outEl[[iG, 2]] = uuG;
    BB =   {{dNadx[[1]], 0,   dNadx[[2]], 0, dNadx[[3]], 0,  dNadx[[4]], 0},
            {0, dNady[[1]], 0, dNady[[2]], 0, dNady[[3]], 0,  dNady[[4]]  },
            {dNady[[1]],dNadx[[1]], dNady[[2]],dNadx[[2]], dNady[[3]],dNadx[[3]], dNady[[4]],dNadx[[4 ]]  }};
    {{x, y}, w} = allGP[[iG]] ;
    If[maxE == 4,  Ma =  {{x, 0, 0, 0}, {0, y, 0, 0}, {0, 0, x, y} }   ]  ;  (*  4 enhancements  rows: e11,e22,g12  *)
    If[maxE == 7,  Ma  =  {{x, 0, 0, 0 , x* y, 0, 0}, {0, y, 0, 0, 0, x *y, 0}, {0,  0, x, y, 0 , 0, x *y} } ];
    If[maxE == 13,
     Ma  =  {{x, 0, 0, 0 , x* y, 0, 0, x^2 Sign[x], 0, 0, y^2 Sign[y],  0, 0},
             {0, y, 0, 0, 0, x *y, 0, 0, x^2 Sign[x], 0, 0, y^2 Sign[y], 0},
             {0, 0, x, y, 0 , 0, x *y, 0, 0, x^2 Sign[x], 0, 0, y^2 Sign[y]} } ]; (* 13 needs more GP *)
    Ma     *= (dV0/dV);
    DD     += Transpose[Ma]. Estiff. Ma * dV;
    LL     += Transpose[Ma].Estiff.BB *dV;
    Ab     +=  Transpose[Ma]. Estiff.(getUStrain0[e,xxG][[1;;3]] )*dV -  Transpose[Ma]. (getUStress0[e,xxG][[1;;3]] )*dV ;
    stress +=  Estiff. ( (BB.uuef) - (getUStrain0[e,xxG][[1;;3]] ) ) *dV  +   (getUStress0[e,xxG][[1;;3]] )*dV ;
    ] ; (* iG *)
    epsilonalpha =  Inverse[DD]. (Ab - LL.uuef );  (* parameters for  epsilon *)

    For[iG = 1, iG <= maxG*maxG, iG++,
     {Na, dNadx, dNady, dV} = {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     BB =   {{dNadx[[1]], 0,   dNadx[[2]], 0, dNadx[[3]], 0,  dNadx[[4]], 0},
              {0, dNady[[1]], 0, dNady[[2]], 0, dNady[[3]], 0,  dNady[[4]] },
              {dNady[[1]],  dNadx[[1]],  dNady[[2]],   dNadx[[2]],  dNady[[3]], dNadx[[3]], dNady[[4]], dNadx[[4 ]] }};
     outEl[[ iG, 3 ]] = BB.uuef   + Ma . epsilonalpha;
     outEl[[ iG, 4 ]] =   stress /dV0  ;
    ];
    Partition[ Flatten[outEl], 10]
];


(*calculation and graphic presentation of pore pressure and water velocities in CPE*P-element*)  
Options[postProcessCPEP] = {verbose -> False};
postProcessCPEP[e_,  ppe_ , xxe_, {maxG_,  maxGredu_, maxGRHS_}, OptionsPattern[]] :=
  Module[{nnode, xxG,ppG, EstiffWS, a, b, NaALL, dNadxALL, dNadyALL, dVAll,aux, Na, dNadx, dNady, dV, B, iG, vw ,outEl, maxG2, oV, ppAv,xxAv,kkk},
    oV = OptionValue[verbose]; 
   nnode = Length[xxe];
   B = Array[0 &, {nnode,2}];
 
   xxAv = Total[xxe] / nnode ; 
   ppAv = (Total[ppe] / nnode -xxAv[[2]] ) * 10;    (* average pp  [kPa] in the element  *)
   EstiffWS=  getUSeepageTensor[e,  xxAv , ppAv ];  (* evaluate Seepage properties at gravity centre of the element *) ;
  {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, 1];
  maxG2 = Length[dVAll]; 
  outEl = {};
   For[iG = 1, iG <= maxG2, iG++,
     {Na, dNadx, dNady, dV} = {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
      xxG =  Na. xxe ;  
      ppG =  Na. ppe ;
     Do[ B[[a]] = {dNadx[[a]], dNady[[a]] } , {a,nnode}];  (* a *)
     vw=-EstiffWS.(Sum[B[[a]]*ppe[[a]], {a, 1, nnode  }  ]);
     kkk = EstiffWS[[1,1]]; 
     AppendTo[  outEl, ({xxG , vw,  ppG, kkk } // Flatten )  ];     (* temporarily output the permeability kkk *)
   ]; (*iG*)
      outEl
];  (* water veloity will be calculated only with in maxGredu Gauss points (*set maxGredu to 1*) *)


getSoluAtNode[a_, mesh_ , solu_ ]  :=  Module[{gg,elements, xx, reduNodes,eaux,b,ap},
{elements, xx, reduNodes} = mesh;
b=a; ap = Position[reduNodes[[All,1]],a ]; If[ Length[ap] >0, ap = ap[[1,1]]; b= reduNodes[[ap,2]]];
eaux=elements//Flatten//DeleteDuplicates//Sort;   (* sorted nodes really used by elements *)
solu[[Position[eaux,a][[1,1]] ]]
 ];


End[]
EndPackage[ ];
$Context = "FEM`Plane10FE`";

Print[ Style["You are in the context FEM`Plane10FE` with CAX elements that provides ",Bold], "
         getCartD, getNadS                                                                      (*cartesian derivatives*)
         getStiffSRI, getStiffSRICAX, getStiffR, getStiffEAS, getStiffP                         (*element routines*)
         postProcessCPE, postProcessCAX, postProcessEAS, postProcessCPEP                        (*postprocessing element routines*)
		 getSoluAtNode
		 getxxGPs, getNormalVector                                                              (* for traction *)
 "];
