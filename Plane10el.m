(* ::Package:: *)

(* main Mma package for linear 2D problems
  by A. Niemunis and I. Melikayeva 2013 -2020
 Installation:
 
1) go to the directory shown by the Mathematica's  global variable $UserBaseDirectory.   It should be something like
   C:\Dokumente und Einstellungen\xxx\Anwendungsdaten\Mathematica\   or   C:\Windows\xxx\Application Data\Mathematica\
   where 'xxx' is your user name  under windows
2) go deeper to the subdirectory \Applications\ and make a new directory  FEM there
3) copy all files of the project: 
      Plane10BasicTools.m
      Plane10el.m
      Plane10FE.m
      Plane10FEexotic.m
      Plane10G.m
      Plane10M.m
      Plane10U.m
      Plane10xi.m 
 to the new directory.
4) Begin a Mathematica session with:  Needs["FEM`Plane10el`"] or try out one of the enclosed examples *.nb 
 *)

(*
     26.05.2020  streamlines added in postProcessP
                 getURegionFunction  defines where to plot contours and streamlines in postProcessP
     26.05.2020  rapaired plot deformed mesh
                  (nDim ,  nodeGlobalDofsList) now global variables so removed from lists of function arguments
                   calculation of this pair hidden at the end of  the function assignElementType[mesh];
     26.05.2020  CAX is   implemented
     
*)


BeginPackage["FEM`Plane10el`",{"FEM`Plane10BasicTools`","FEM`Plane10U`","FEM`Plane10M`","FEM`Plane10FE`","FEM`Plane10G`" }]



canonicalFormOfMPCEquations::usage = "Syntax: canonicalFormOfMPCEquations[mesh_,nodeGlobalDofsList_,  OptionsPattern[]] returns  allConstraints  which is a list of records.
		Each record  is a list of triples,    { {k1, a, i}, {k2,b,j}, {k3,0,0} }  i.e. it consist of one of more triples   {k , a, i} denoting
		coefficient  k  at  DOF i of node a  in equation.   The last triple (obligatory) has the node number =0, as in the third triple here, then k3
		is interpreted as the RHS value, i.e.  the above record corresponds to the equation  k1 u_ai + k2 u_bj  + ... = k3.
		The canonical form is the one used by  listOfMPCEquations.   Other constraints  (DirichletBC, listOfPinPairsF,  listOfPinPairsU)
		will be converted to the records of listOfMPCEquations (as special cases)  and appended to it output as allMPCEquations.
		If two MPC are applied to the same nodes and to the same DOFs then: if the sequence of nodes and all coefficients  are identical then double MPC will be
		removed otherwise they will be ''added''   The default option is  verbose -> False. This prevents some printing of intermediate results.   
          The module belongs to the main Package Plane10el.  ";



calculateGlobalMatrices::usage = "Syntax:  {KglobOrig ,RglobOrig,unknownsGlob } = calculateGlobalMatrices[mesh_,   ListOfElementTypes_,  OptionsPattern[] ]
		returns  {Kglob ,RglobOrig,unknownsGlob}  for the solver.  \n\
		Firstly,  the vector symbolic  DOFs  of unknowns  {u1[1],u2[1], u1[2], ... } = unknownsGlob is calculated.
		DOFs of each subsequent node are selected judging by nodeGlobalDofsList[[a,1]] and  appended.
		Note that each nodal record  nodeGlobalDofsList[[a]]  = {dofs,  globalPosition} contains:
		dofs = list of numbers of DOFs and globalPosition =  position of the first DOF in the RHS.
		Secondly concentrated loads will be applied to RHS. \n\
		Thirdly constructors of all elements are called. They return stiffness and contributions to the nodal forces from distrubuted loads (including tractions).
		KglobOrig  RglobOrig at initialized  locally inside  calculateGlobalMatrices.   \n\
		The contributions   RR to the RHS from elements are aggregated to  RglobOrig  in a double loop over all nodes and their DOFS.
		The contributions  KK  to the stiffness  from elements are aggregated to   KglobOrig   in a quadruple loop over all node pairs and their DOFs pairs.  
 -------------------------------
         The default option  are 
             verbose -> False              This prevents some printing of intermediate results.  
            oldSoluP  -> pustySymbol       previous results are non-existent (previous heads can be used to calculate degree of saturation and further the permeability)
----------------------------------
        The module belongs to the main Package Plane10el. ";

imposeDirichletAlgebraically::usage = "Syntax:: imposeDirichletAlgebraically[mesh_,KKorig_,RRorig_,unknownsGlobOrig_,allConstraints_]
		returns {Kglob, Rglob, unknowns}  i.e. the  modified stiffness,  the modified RHS and modified unknowns. The modification is the extension of
		the initial  ,KKorig_,RRorig_,unknownsGlobOrig_ according to the method with Lagrange multipliers. A saddle matrix Kglob has
		the structure Kglob = {{KKorig,BT },{B,0}}.  Zhe extended system  can be solved with
		usual Mma solver, prowided the extension NullSpace[BT] does not exist.  The module belongs to the main Package Plane10el.  ";  	
		
penalizeConstraints::usage = "Syntax: {Kglob, Rglob, unknowns} = penalizeConstraints[mesh_,KKorig_,RRorig_,unknownsGlobOrig_, allConstraints_, penalty_:10^10. ]
     The procedure imposes boundary conditions and MPC  on the system  {Kglob, Rglob, unknowns}  using  penalizations. The BC and the MPC are handled  with the same method 
      The module belongs to the main Package Plane10el. ";				

solveGlobalSystem::usage = "Syntax:  {UglobSol,PSol,GammaSol} = solveGlobalSystem[Kglob_,Rglob_,unknowns_]
		calls  solu= Solve[Kglob.unknowns == Rglob, unknowns] [[1]].
		The unknowns is a simple list. Its components are  converted to strings and put to unkString. This list
		is divided into types: U1unk,U2unk,..,Punk,..Gunk  and then the solu rules are applied to individual type-lists with
		results going to  U1Sol, U2Sol, .. PSol,...GSol.  It is assumed that   U1Sol and U2Sol  have the same length and can
		be combined to  UglobSol  = {{U1,U2}_1 ,{U1,U2}_2, ... }. The pairs   ()_1, ()_2 do  not necessarily correspond to nodes 1,2,...
		PSol is a list of hydraulic potentials  {P_1, P_2, ...}  not necessarily   at nodes 1,2,..
		GammaSol is a list of Lagrange multipliers which are added  as g[i] to the vector of unknowns
		In the Lagrange method, i.e.  if imposeDirichletAlgebraically[] and not penalizeConstraints[]  is chosen.
		The values g[i] are reactions to constraints. Other components like Omega12Sol,Omega23Sol,... W1Sol,W2Sol,.. are  not output as yet. 
        The module belongs to the main Package Plane10el. ";

postProcessU::usage = "Syntax: outputGl = postProcessU[mesh_, ListOfElementTypes_, Uglobsol_,  nodeGlobalDofsList_,  OptionsPattern[]  ]
		For each element e in turn the postProcessCPE or  postProcessHE   postProcessEAS is called
		depending on the type of element from ListOfElementTypes[[e]].
		The result goes to variable outEl and then these outEl are merged to  a large list  outputGl.
		Each line in  outputGl corresponds to a single GP and contains: {xxG, uuG, epsilon , stress} // Flatten namely 
-----------------
        for plane strain: {x,y,ux,uy,epsxx,epsyy,gammaxy,sigxx,sigyy,sigxy} = 10 components 
        for axisyxmmetry: {r,z,ur,uz,epsrr,epstt,epszz,gammarz,sigrr,sigtt,sigzz,sigrz} = 12 components . 
-----------------
         The module belongs to the main Package Plane10el. ";

postProcessP::usage = "Syntax:  postProcessP[mesh_, ListOfElementTypes_, PGlobsol_,  nodeGlobalDofsList_,   OptionsPattern[] ]
		A loop  calls  outEl= postProcessCPEP[e,...]  for all elements. The resulting outEl are merged to a large  list outputGl.  
		Each record in outputGl pertains to a single GP and contains 
---------------------
       {x,y, wx , wy, pp }   
-----------------
       The default option    verbose -> False  prevents some printing of intermediate results.  
        The module belongs to the main Package Plane10el.    ";
        

   


(* ============================================== executables are private unless given usage ==================================================================================== *)
Begin["`Private`" ]

Options[canonicalFormOfMPCEquations]  = {verbose -> False};
canonicalFormOfMPCEquations[mesh_, nodeGlobalDofsList_, OptionsPattern[]]:= Module[{allMPCEquations, xx,nnode, allEqNodes , dirichlet,value,
                                                                  a,i,npinU,npinF,aU,bU,aF,bF,listU,listF,pinU,pinF,oV},
 oV = OptionValue[verbose] ;
xx=mesh[[2]]; nnode=Length[xx];
allMPCEquations=listOfMPCEquations;
allEqNodes =  allMPCEquations[[All,All,2]]  //Flatten ;    (* DeleteDuplicates ? *)
If[ Max[allEqNodes] > nnode ||  Min[allEqNodes] < 0,     (* if node == 0 then k counts as RHS *)
   Print[ "Error in canonicalFormOfMPCEquations: listOfMPCEquations contains nodes ", allEqNodes ," outside (0 - ", nnode," ) range"]; Abort[];];

 If[oV, Print[ "number of Constraints before adding Dirichlet BC is " , Length[allMPCEquations] ]];
    Do[  (* loop over all nodes and their DOFs for DirichletBC *)
      {dirichlet,value} = getUDirichletBC[xx[[a]], a, i]  ;
  If[oV, Print[ " a=",a,"  Dirichlet=", dirichlet]; ];
        If[ dirichlet,  AppendTo[allMPCEquations,{{1,a,i},{value,0,0}}]  ] ;
         ,{a,1,nnode}, {i,nodeGlobalDofsList[[a,1]]}
         ];
(* handle displacement PIN-MPC *)
 npinU=Length[listOfPinPairsU];
 Do[ {aU,bU}=listOfPinPairsU[[ipinU]];
   If[ aU>nnode || bU > nnode,  Print["Error in canonicalFormOfMPCEquations:  listOfPinPairsU[[",ipinU,"]]=", {aU,bU}  ] ; Abort[];  ];
   listU=Intersection[nodeGlobalDofsList[[aU,1]],nodeGlobalDofsList[[bU,1]],{1,2}]; (* intersection of 3 sets *)
   If[ listu != {1,2},  Print["Error in canonicalFormOfMPCEquations:  listU at ipinU=",ipinU, " is ", listU   ] ;   Abort[];  ] ;
   Do[ AppendTo[ allMPCEquations, {{1,aU,i},{-1,bU,i},{0,0,0}}]  , {i,listU} ];
  ,{ipinU,1,npinU}];
(* handle full PIN-MPC *)
npinF=Length[listOfPinPairsF];
 Do[{aF,bF}=listOfPinPairsF[[ipinF]];
    If[aF>nnode || bF>nnode   ,   Print["Error in canonicalFormOfMPCEquations: listOfPinPairsF[[",ipinF,"]]=", {aF,bF}  ] ; Abort[];  ];
    listF=Intersection[nodeGlobalDofsList[[aF,1]],nodeGlobalDofsList[[bF,1]] ];
    Do[AppendTo[allMPCEquations,{{1,aF,i},{-1,bF,i},{0,0,0}} ],      {i,listF}];
,{ipinF,1,npinF}];

DeleteDuplicates[allMPCEquations]
];


Options[imposeDirichletAlgebraically] = {verbose -> False, quiet-> False};   
imposeDirichletAlgebraically[mesh_,KKorig_,RRorig_,unknownsGlobOrig_, allConstraints_, OptionsPattern[]]:=
      Module[{xx,nnode,nEq, DOFglob,Kglob,Rglob,unknowns, kMatrix,k0Matrix,equation,ndof,c,a,i, hereDOFs, offset,  idof,eq,d,b,j,k,l,gammax},
 oQ =   OptionValue[quiet];
 oV =   OptionValue[verbose]; 
If[Not[oQ], Print["IMPOSING BOUNDARY CONDITIONS - imposeDirichletAlgebraically"] ];

xx=mesh[[2]];nnode=Length[xx];
nEq  = Length[allConstraints ];DOFglob=nDim+nEq;     (* nDim = tot. number of DOFs calculated by DimensionsGlobOrig   of the package Plane10BasicTools     *)

Kglob= Array[0 &, {DOFglob, DOFglob}];
Rglob= Array[ 0 &,DOFglob];

kMatrix= Array[0 &, {nDim, nEq}]; k0Matrix= Array[0 &,nEq];

Do[ equation=allConstraints[[eq]]; ndof=Length[equation];

   Do[{c,a,i}=equation[[idof]];
       {hereDOFs, offset}= nodeGlobalDofsList[[a]] ;
       If[!MemberQ[ hereDOFs , i],  Print["Error in imposeDirichletAlgebraically:  DOF= ",i, "absent in node ",a, ".  It has only " , hereDOFs  ]; Abort[];];
        kMatrix[[ offset-1+ Position[hereDOFs,i][[1,1]],eq]]+= c;
      ,{idof,1,ndof-1}];  (* omit the last triple *)
  {d,b,j}=equation[[ndof]]; k0Matrix[[eq]]+= d;   (* d,b should be zero*)
  ,{eq,1,nEq}];

Kglob[[1;;nDim,1;;nDim]] =KKorig ;
Kglob[[1;;nDim,nDim+1;;nDim+nEq]] = kMatrix ;
Kglob[[ nDim+1;;nDim+nEq,1;;nDim]] = Transpose[ kMatrix ];
Rglob[[1;;nDim]] =RRorig ;
Rglob[[nDim+1;; nDim+nEq]]= k0Matrix;

gammax= Array[g,nEq]; unknowns= Array[0 &, nDim+nEq];

Do[unknowns[[k]]+=unknownsGlobOrig[[k]],{k,1,nDim}];Do[unknowns[[k+nDim]]+=gammax[[k]],{k,1,nEq}];
If[Not[oQ], Print["     Completed..."] ];
{Kglob, Rglob, unknowns}];


(* statics, each node has 1 dofs *)


Options[penalizeConstraints]  = {verbose -> False, quiet ->  True}; 
penalizeConstraints[mesh_,KKorig_,RRorig_,unknownsGlobOrig_, allConstraints_, penalty_:10.0^10, OptionsPattern[] ] := 
Module[ {Kglob, Rglob,unknowns,nEq,equation,ndof,c,a,i,d,b,j,idof,jdof,oQ, oV},
oQ =   OptionValue[quiet]; 
oV =   OptionValue[verbose]; 
 If[Not[oQ], Print["IMPOSING BOUNDARY CONDITIONS - penalizeConstraints"] ];
Kglob= KKorig; Rglob = RRorig; unknowns=unknownsGlobOrig;
(* handle BC  *)
(* handle equation-MPC of type  sum_ {n=1}^ndof(  k_ {n} . u_{n a i} ) - k_ {0} == 0 , free coefficient k_ 0 is obligatory and appears as {k_ 0,0,0}  in last element of equation *)
nEq  = Length[ allConstraints ];
Do[ equation = allConstraints[[ eq ]];  ndof = Length[ equation ];
    Do[ {c,a,i} = equation[[idof]]; {d,b,j} =equation[[jdof]];
        If[!MemberQ[nodeGlobalDofsList[[a,1]],i], Print[Style["Error in penalizeConstraints:  DOF= "  , 14, Red, Bold],Style[i  , 14, Red, Bold],
                                                  Style["  does not exist for chosen ElemetType. Check following input functions: listOfPinPairsU, listOfPinPairsF, listOfMPCEquations."  , 14, Red, Bold]]; Abort[];];
        Kglob[[ nodeGlobalDofsList[[a,2]]-1+Position[nodeGlobalDofsList[[a,1]], i ][[1,1]],  nodeGlobalDofsList[[b,2]]-1+Position[nodeGlobalDofsList[[b,1]], j ][[1,1]] ]] += c*d*penalty,  {idof ,1, ndof-1},{jdof ,1,ndof-1}];
    Do[ {c,a,i} = equation[[ndof]]; {d,b,j} =equation[[jdof]]; Rglob[[ nodeGlobalDofsList[[b,2]]-1+Position[nodeGlobalDofsList[[b,1]], j ][[1,1]] ]] += c*d*penalty,   {jdof ,1,ndof-1}];   (* a and i should be both 0 here *)
  ,{eq, nEq}];
 If[Not[oQ], Print["     Completed..."] ];
{Kglob, Rglob, unknowns}];


Options[calculateGlobalMatrices]  = {verbose -> False, oldSoluP ->  pustySymbol , oldSoluS -> pustySymbol , showPP -> False, quiet -> False };
calculateGlobalMatrices[mesh_,  ListOfElementTypes_ , OptionsPattern[] ] :=  Module[{nEl, nnode, nnods, cond, Type, xxGC, elements, xx, reduNodes,  Cload, nel, nextDOFs, nCload, pos1,
          Rglob, Rglob2,RglobOrig, KglobOrig,  i,j, thisElType, xxe, KK, RR,   ListOfAllunknowns, unknownsGlob, e, nodeLocalDofsList,tt,a, ag,bg,posa1,posb1, soluP, soluS, PPP, showPPP, 
          ppAv, head, headAv, headAv0, zAv, stressAv,enodes, 
          plusak,plusbk,nDOFsIna,nDOFsInb,  thisDOFs ={0,0}, GaussInt,oV,oQ},
 oV = OptionValue[verbose] ;
 oQ =   OptionValue[quiet] ;
 soluP  = OptionValue[oldSoluP] ;       (* previous hydraulic solution  from nodes  *)
 soluS =  OptionValue[oldSoluS] ;      (* previous stress solution from GPs   *)
 showPPP =  OptionValue[showPP] ;  
 PPP = {};   (* for debugging show permeability field and the pp-field used for the permeability  *)
{elements, xx, reduNodes} = mesh; nnods = Length[xx]; nel = Length[elements];

(*initialization of variables and matrices*)
   nodeLocalDofsList = Array[0 &, nel];
   KglobOrig = Array[0 &, {nDim,nDim}];    (* nDim is a global variable  = tot. number of DOFs calculated by DimensionsGlobOrig   of the package Plane10BasicTools     *)
   RglobOrig = Array[0 &, nDim];
   Rglob2 = Array[0 &, nDim];
   Rglob = Array[0 &, nDim];
   Clear[ u1,u2,u3,\[Omega]12,\[Omega]23,\[Omega]13,T,P,z1,z2,z3,w1,w2,w3 ];  
   ListOfAllunknowns={u1,u2,u3,\[Omega]12,\[Omega]23,\[Omega]13,T,P,z1,z2,z3,w1,w2,w3};

   unknownsGlob={};
    Do[ nextDOFs =  ListOfAllunknowns[[#]][a] &/@ nodeGlobalDofsList[[a,1]]   ;
        AppendTo[unknownsGlob, nextDOFs ]//Flatten;
      ,{a,1,nnods}];

   Do[  (* a loop over all global nodes to add concentrated loads to the correct position of the RHS = Rglob2   *)
        pos1=  nodeGlobalDofsList[[a,2]] ;      (* position of the first DOF of node a in the global vector of DOFs *)
         thisDOFs = nodeGlobalDofsList[[a,1]] ;   (* DOF-labels at node a *)
         Cload = getUCload[ a ];
         If[ Length[thisDOFs ] >= 2,      thisDOFs  =  thisDOFs[[1;;2]] ];       (* number of DOFS here *)
         If[ thisDOFs == {1,2}, Rglob2[[ pos1 ;; pos1+1 ]]  +=  Cload   ];        (* Cload contains usually two DOFs beginning with 1 *)
       ,{a,1,nnods}   ];

(* Global system*)
 If[Not[oQ] , Print["BUILDING GLOBAL STIFFNESS MATRIX AND GLOBAL RHS"];   Print[ProgressIndicator[Dynamic[e/nel]]] ];
   
         
        
          For[e = 1, e <= nel, e++,   (*------------------------------------------------------------\[Rule]>>>>>  *)
	     xxe = xx[[#]] & /@ elements[[e]]; 
	      nnode = Length[xxe];    
	     ppAv=. ;  
	     If[numericQ[soluP], head =  soluP[[ nodeGlobalDofsList[[#,2]]    ]] & /@ elements[[e]]  ;  (* soluP water head [m] from  the previous solution *)
	                        zAv = Total[xxe[[All,2]]] / nnode;    (* geodetic height *) 
	                        headAv = Total[ head] /nnode;    (* ..Av means average in element *)
	                        ppAv =   (headAv - zAv) * 10 ;  (* pp = true pore pressure *)
	                        If[  showPPP && e==1,  Print[" numeric soluP:   e=",e," ppAv=",ppAv, " obtained from headAv= ", headAv, " and  zAv=", zAv ]   ];                      
	       ] ;  
	     If[showPPP, AppendTo[PPP, Flatten[ { (Total[xxe ] / nnode) , ppAv   }  ] ]];  (*  PPP collects {x,y, pp} from individual elements for output check   *)   
	     
	    
	     
	      stressAv=0;  (* for the case stiffness depends on previously calculated stress,  stressAv  should be evaluated *)     
	      If[  numericQ[soluS] ,  aPlaceholder= 0 
	     (* Andrzej, write a here a few lines that 
	                                extract GP-stresses  from  soluS  for this element; 
	                               then calculate stressAv 
	                               to be send to getStiffXXX[ ...,  oldSoluS \[Rule] stressAv] 
	         *)
	     ];  
	      	       
	    
	    
         thisElType = ListOfElementTypes[[e]];
	     GaussInt = getUGaussInt[ thisElType ]; 

         nodeLocalDofsList=getDOFsList[ thisElType ];
         If[oV, Print["e=",e," typ=",thisElType," GaussInt =",GaussInt ]];
         If[MemberQ[{"CPE4SRI","CPE8SRI","CPE9SRI","CPE3SRI"} ,thisElType],    {KK, RR} = getStiffSRI[e, nodeLocalDofsList[[1]], xxe,   GaussInt ]];
         If[thisElType == "CPE4R",                                              {KK, RR} = getStiffR[e,nodeLocalDofsList[[1]],xxe,  GaussInt ]];
         If[MemberQ[{"CAX4SRI","CAX8SRI","CAX9SRI","CAX3SRI"} ,thisElType],    {KK, RR} = getStiffSRICAX[e, nodeLocalDofsList[[1]], xxe,   GaussInt , verbose-> oV]];
         If[thisElType == "CPE4EAS",                            				{KK, RR} = getStiffEAS[e, nodeLocalDofsList[[1]], xxe,  GaussInt ]];
         If[thisElType == "CPE4HE",                             				{KK, RR} = getStiffHE[e, xxe, GaussInt ]];
         If[MemberQ[{"CPE4P" , "CPE8P", "CPE3P" , "CPE6P"  },  thisElType ] ,   {KK, RR} = getStiffP[e, nodeLocalDofsList[[1]], xxe, GaussInt , verbose-> oV, oldSoluP -> ppAv ]  ];  (* ppAv may be symbolic here*)
         If[thisElType == "Cu8p4w9",   tt=Sum[nodeLocalDofsList[[1]][[i]],{i,1,Length[elements[[e]]]}]; KK=Array[1&,{tt,tt}]; RR=Array[1&,tt];];

       (*   Assemble RR   of  this element  *)
        If[oV, Print[ "before Assembling RR of element ", e ] ]; 
        
        enodes = elements[[e]]; nnode = Length[enodes];
         
        For[a = 1, a <= nnode, a++,   (* loop over local nodes of the current element e *)
            ag = enodes[[a]];         (* ag = global number  of node a *)
            nDOFsIna  =   Length[nodeLocalDofsList[[2,a]]];  (* number of DOFs in a  *)
             posa1  = nodeGlobalDofsList[[ag,2]];  (* posiiton of the first DOF of node a in the global vector of DOFs *)
            Do[
                  plusak = Position[ nodeGlobalDofsList[[ag,1]], nodeLocalDofsList[[2,a,k]] ][[1,1]]  ;    (* position of the k-th DOF  of a  on the list of global DOFs of ag *)
                  RglobOrig[[ posa1 -1+ plusak  ]] += RR[[  nodeLocalDofsList[[3,a]]-1+k ]]
              ,{k,1, nDOFsIna}  ] ;
          ];

 (*   Assemble KK of  this element  *)
  If[oV, Print[ "before Assembling KK of element ", e ] ]; 
  For[a = 1, a <= nnode, a++, (* loop over nodes of the current element e *)
       ag = enodes[[a]];    (* ag = global number  of node a *)
       nDOFsIna  =   Length[nodeLocalDofsList[[2,a]]];
       posa1  = nodeGlobalDofsList[[ag,2]];  (* posiiton of the first DOF of node a in the global vector of DOFs *)
  For[b = 1, b <= nnode, b++,
       bg = enodes[[b]];        (* bg = global number  of node b*)
       nDOFsInb  =   Length[nodeLocalDofsList[[2,a]]];
       posb1  = nodeGlobalDofsList[[bg,2]];
       Do[  plusak = Position[ nodeGlobalDofsList[[ag,1]], nodeLocalDofsList[[2,a,k]] ][[1,1]]  ;
            plusbk = Position[ nodeGlobalDofsList[[bg,1]], nodeLocalDofsList[[2,b,l]] ][[1,1]]  ;
           KglobOrig[[  posa1 -1+ plusak ,   posb1 -1+ plusbk ]] += KK[[ nodeLocalDofsList[[3,a]]-1+k , nodeLocalDofsList[[3,b]]-1+l ]]
      ,{k,1,nDOFsIna}
      ,{l,1,nDOFsInb } ]; (* do do loops *)
  ]];  (* for for loops *)
    ]; (* next element e  loop *)
    
     If[showPPP,  
              Print[ "pore pressures PPP from previous calculation  = globalAux1 \n permeability  k = globalAux2 \n divergence - n dS = globalAux3  "]; 
              globalAux1 =  PPP  ;  
              globalAux2 = { PPP[[#,1]], PPP[[#,2]] , getUSeepageTensor[ #,  PPP[[#,1;;2]], PPP[[#,3]] ][[1,1]]   } &  /@ Range[ nel ] ;    
              globalAux3 = { PPP[[#,1]], PPP[[#,2]] , getUwaterSource[ #,  PPP[[#,1;;2]], PPP[[#,3]] ]   } &  /@ Range[ nel ] ;    
               ]; 
If[Not[oQ],  Print["  Completed..."] ];  
RglobOrig += Rglob2;
{KglobOrig ,RglobOrig,unknownsGlob //Flatten }
];



Options[solveGlobalSystem] = {verbose -> False, quiet-> False};
solveGlobalSystem[Kglob_,Rglob_,unknowns_, OptionsPattern[] ] :=
  Module[{solu, e,GaussInt,nodeLocalDofsList,nodeGlobalDofsList,nDim,tt,
         unkString,U1unkn,U2unkn,U3unkn,\[Omega]12unkn,\[Omega]23unkn,\[Omega]13unkn,Tunkn,Punkn,W1unkn,W2unkn,W3unkn,Gunkn, U1Sol,U2Sol,U3Sol,
          Omega12Sol,Omega23Sol,Omega13Sol,TSol,PSol,W1Sol,W2Sol,W3Sol,GammaSol,oQ, 
         UglobSol},
 oQ =   OptionValue[quiet] ;         
If[Not[oQ], Print["SOLVING THE GLOBAL SYSTEM"]  ]; 
solu =   Quiet[ Solve[Kglob . unknowns == Rglob, unknowns]][[1]] ;
unkString=ToString[#]&/@unknowns;
U1unkn=Select[unkString,StringMatchQ[#,"u1*"]&]//ToExpression;   (* different types of unknowns separately *)
U2unkn=Select[unkString,StringMatchQ[#,"u2*"]&]//ToExpression;
U3unkn=Select[unkString,StringMatchQ[#,"u3*"]&]//ToExpression;
\[Omega]12unkn=Select[unkString,StringMatchQ[#,"\[Omega]12*"]&]//ToExpression;
\[Omega]23unkn=Select[unkString,StringMatchQ[#,"\[Omega]23*"]&]//ToExpression;
\[Omega]13unkn=Select[unkString,StringMatchQ[#,"\[Omega]13*"]&]//ToExpression;
Tunkn=Select[unkString,StringMatchQ[#,"T*"]&]//ToExpression;
Punkn=Select[unkString,StringMatchQ[#,"P*"]&]//ToExpression;
Gunkn=Select[unkString,StringMatchQ[#,"g*"]&]//ToExpression;
W1unkn=Select[unkString,StringMatchQ[#,"w1*"]&]//ToExpression;
W2unkn=Select[unkString,StringMatchQ[#,"w2*"]&]//ToExpression;
W3unkn=Select[unkString,StringMatchQ[#,"w3*"]&]//ToExpression;
U1Sol = U1unkn/. solu  // Chop;
U2Sol = U2unkn/. solu  // Chop;
U3Sol = U3unkn/. solu   // Chop;
Omega12Sol =\[Omega]12unkn/. solu   // Chop;
Omega23Sol=\[Omega]23unkn/. solu   // Chop;
Omega13Sol=\[Omega]13unkn/. solu   // Chop;
TSol=Tunkn/. solu  // Chop;
PSol=Punkn/. solu   // Chop;
W1Sol=W1unkn/. solu   // Chop;
W2Sol=W2unkn/. solu  // Chop;
W3Sol=W3unkn/. solu   // Chop;
GammaSol = Gunkn/. solu   // Chop;
UglobSol={U1Sol,U2Sol}// Transpose;
If[Length[U1Sol]>0 &&  Not[oQ]  ,Print["displacements are calculated  "]];  
If[Length[Omega12Sol]>0 &&  Not[oQ]  ,Print["rotations are calculated   " (*{Omega12Sol,Omega23Sol,Omega13Sol}//Transpose*)]];
If[Length[PSol]>0 &&  Not[oQ]  ,Print["pore presures are calculated "]];
If[Length[W1Sol]>0 &&  Not[oQ] ,Print["water velocities are calculated  ", {W1Sol,W2Sol}//Transpose]];
{UglobSol,PSol,GammaSol}];


(* to be called directly from a notebook by user *)
Options[postProcessU] = {verbose -> False};
postProcessU[mesh_, ListOfElementTypes_, Uglobsol_,  nodeGlobalDofsList_,  OptionsPattern[] ] := Module[
{elements, xx, reduNodes,nel, i,j,  e, xxe,uPosition,uue, ppe, x, y, ux,uy, e11, e22, g12, ee, s11, s22, s12, ss,vw1,vw2, outEl,
out, output,thisType,GaussInt ,handleCPE,handleEX,handleCAX,handleTypes,oV},

oV = OptionValue[verbose];
{elements, xx, reduNodes} = mesh;   nel= Length[elements];
handleCPE = {"CPE4R","CPE3SRI","CPE4SRI","CPE8SRI","CPE9SRI"};
handleEX  = {"CPE4EAS","CPE4HE"};
handleCAX = {"CAX4R","CAX3SRI","CAX4SRI","CAX8SRI","CAX9SRI"};
handleTypes = (handleCPE~Join~handleEX)~Join~handleCAX;
If[MemberQ[(MemberQ[handleTypes,#]&/@ ListOfElementTypes),False],
         Print["Error in postProcessU: I work with ",handleTypes," only" ]; Abort[]; ];
uPosition=((nodeGlobalDofsList[[#]] & /@ elements)[[All,All,2]]+1)/2;
out = {};
For[e = 1, e <= nel, e++,
    thisType = ListOfElementTypes[[e]];
	GaussInt = getUGaussInt[ thisType ];
    xxe = xx[[#]] & /@ elements[[e]];
    If[thisType == "CPE4EAS",uue = Uglobsol[[#]] & /@ uPosition[[e]];  outEl= postProcessEAS[e, uue, xxe, GaussInt];   ];
    If[thisType == "CPE4HE", uue = Uglobsol[[#]] & /@ uPosition[[e]];  outEl= postProcessHE[e, uue, xxe,  GaussInt];  ];
    If[MemberQ[ handleCPE ,thisType], uue = Uglobsol[[#]] & /@ uPosition[[e]]; outEl = postProcessCPE[ e, uue, xxe, GaussInt];  ];
    If[MemberQ[ handleCAX ,thisType], uue = Uglobsol[[#]] & /@ uPosition[[e]]; outEl = postProcessCAX[ e, uue, xxe, GaussInt];   ];
     out = Join[out,outEl];
   ];
out
(*
{x, y, ux, uy, e11, e22, g12, s11, s22, s12} = Transpose[out];
ee=e11-e11;ss=s11-s11;
output=Transpose[{x,y, ux,uy, e11,e22,g12,ee,s11,s22,s12,ss}];
output
*)
];


Options[postProcessP] = {verbose -> False};
postProcessP[mesh_, ListOfElementTypes_, PGlobsol_,   nodeGlobalDofsList_  , OptionsPattern[]] := Module[
 {elements,xx,reduNodes,nel,i,j,e,deformedxx, xxe,pPosition,eaux,ppe,vw1,vw2,vectorPlotList,countouPlotList,sF, outputGl,outEl,nRedu,xxRedu,thisElType,GaussInt ,oV},
 oV = OptionValue[verbose]; 
 {elements, xx, reduNodes} = mesh;
nel= Length[elements];
If[MemberQ[(MemberQ[{"CPE4P","CPE8P","CPE3P","CPE6P"},#]&/@ ListOfElementTypes),False], 
     Print[ "Error:  postProcessP is avialable only for CPE3P CPE4P CPE6P and CPE8P" ]; Abort[];    ];
pPosition=((nodeGlobalDofsList[[#]] & /@ elements)[[All,All,2]]) ;
deformedxx=xx; eaux=elements//Flatten//DeleteDuplicates//Sort;
outputGl={};
For[e = 1, e <= nel, e++,
    xxe = xx[[#]] & /@ elements[[e]];
	thisElType = ListOfElementTypes[[e]];
    GaussInt = getUGaussInt[ thisElType ];
    ppe = PGlobsol[[#]] & /@ pPosition[[e]];
    outEl= postProcessCPEP[e, ppe,  xxe, GaussInt , verbose -> oV ];
    outputGl = Join[outputGl, outEl];
   ];
 outputGl
];


End[]
EndPackage[ ];
$Context = "FEM`Plane10el`";
SetOptions[$FrontEndSession,"ExportTypesetOptions"->{"PageWidth"->500}]; 
Print[ Style["You are in the context FEM`Plane10el`" ,Bold] , "that provides, \n
         canonicalFormOfMPCEquations, imposeDirichletAlgebraically, penalizeConstraints         (*imposing BC*)
         calculateGlobalMatrices, solveGlobalSystem                                             (*global system and its solution*)
         postProcessU, postProcessP  * + *                                                         (*global postprocessing*)
 "];
