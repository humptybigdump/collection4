(* ::Package:: *)

(*  basic tools for plane10el.m
   by A. Niemunis and I. Melikayeva 2013 -2020
	*)


BeginPackage["FEM`Plane10BasicTools`"]


u1::usage = "nodal displacement, symbolic variable which cannot be private. A member of the package Plane10BasicTools. ";

u2::usage = "nodal displacement, symbolic variable which cannot be private. A member of the package Plane10BasicTools.  ";

T::usage = "nodal temperature, symbolic variable which cannot be private. A member of the package Plane10BasicTools.  ";

P::usage = "nodal pore pressure, symbolic variable which cannot be private. A member of the package Plane10BasicTools.  ";

g::usage = "nodal lagrange multiplier, symbolic variable which cannot be private. A member of the package Plane10BasicTools.  ";

nDim::usage = "total number of degrees of freedom calculated by DimensionsGlobOrig. A member of the package Plane10BasicTools. ";

numericQ::usage = "Syntax numericQ[expr] similar to NumericQ from Mma but exteded for lists ";

symbolQ::usage = "Syntax: symbolQ[t_]:=\[Not]NumberQ[t] but works also with  lists and arrays. True means that at least one component is symbolic  ";

nodeGlobalDofsList::usage = "it is a global list of the length equal to the  length  of the original mesh  Length[mesh\[LeftDoubleBracket]2\[RightDoubleBracket]]. 
    {dofs,  globalPosition}  =  nodeGlobalDofsList\[LeftDoubleBracket] inode \[RightDoubleBracket],  for example   nodeGlobalDofsList\[LeftDoubleBracket]362\[RightDoubleBracket] returns  {{1,2},681} 
     and means that the node 362 has two DOFs ux,uy and ux has the position 681 in the solution  UglobSol.    
-----------
    inode = the original node number at the given xx  before  RenumberMultipleCoincidingNodes[].      
    dofs  = a list of DOFs assigned to  knode at the position of xx\[LeftDoubleBracket]inode\[RightDoubleBracket]. Due to RenumberMultipleCoincidingNodes[]  knode may be smaller than inode. 
     globalPosition = position of the FIRST DOF of knode  the in global vector of unknowns, usually called  UglobSol or PSol .  
--------------
The list is a member of the package Plane10BasicTools  ";

DimensionsGlobOrig::usage = " Syntax : {nDim,nodeGlobalDofsList} =  DimensionsGlobOrig[mesh_,ListOfElementTypes_]
Returns  {nDim,nodeGlobalDofsList} = global dimension of RHS and list of labels of individual global nodes.
 The  DOF-labels are
1  - ux  (displacement)        2  - uy  (displacement)        3  - uz  (displacement)
4  - \[Omega]xy  (rotation)           5  - \[Omega]yz  (rotation)          6  - \[Omega]zx  (rotation)
7  - T    (temprature)         8  - p   (pore pressure)       (9-11)  - ND   (not defined)
12 - wx   (water velocity)     13 - wy    (water velocity)    14 - wz    (water velocity)
The list of labels  describes  the anatomy of the RHS (and stiffness).
The purpose of the module is to determine  all DOF-labels required at the global node a. This can be done judgding by the
DOFs attributed to this node by individual docking elements (depending on the type of each element: CPE4, CPE4P ...).
Usually  the connected nodes will have the same DOFs in each element. It may happen, however, that  connecting
elements of different type the global node must encompass different types of DOFs.
 For a given global node  the labels of DOFs from all  docking  elements  are  collected.
 The components of such list are made unique and everything is sorted.
The labels from element is stored to  typeDOFs[[e]]  and then the unique list of labels is created. 
The module is a member of the package Plane10BasicTools  ";

getDOFsList::usage = " Syntax :  nodeLocalDofsList = getDOFsList[ ElementType_]; 
For a given ElementType (for example CAX8SRI) getDOFsList returns three lists:  nodeLocalDofsList  ={list1,list2,list3}. 
The length of each list is equal to the number of nodes in this kind of elements  (8 for CAX8SRI).   
------------------
 list1 =  numbers of DOFs in each node, {2,2,2,2,2,2,2,2} for    CAX8SRI  
 list2 =  DOF-labels of each DOF in each node; {{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2}} for    CAX8SRI  
 list3 =  position of the first DOF  of the node  in the RHS of element ; {1,3,5,7,9,11,13,15} for    CAX8SRI  
--------------------
The  DOF-labels are
1  - ux  (displacement)        2  - uy  (displacement)        3  - uz  (displacement)
4  - \[Omega]xy  (rotation)           5  - \[Omega]yz  (rotation)           6  - \[Omega]zx  (rotation)
7  - T    (temprature)         8  - p   (pore pressure)       (9-11)  - ND   (not defined)
12 - wx   (water velocity)     13 - wy    (water velocity)    14 - wz    (water velocity)
The module is a member of the package Plane10BasicTools
";

flattenBlockMatrix::usage = "Syntax: K2 = flattenBlockMatrix[K] given a block matrix K with dimensions  {n1, n2, b1, b2}  
reshape it to dimensions {n1*b1, n2*b2 } 
The module is a member of the package Plane10BasicTools";

splitToSquareBlocks::usage = " Syntax: K2 = splitToSquareBlocks[ Kin , nn ] given a matrix K with dimensions  {n1, n2}  reshape it
to block matrix with dimensions {n1/nn, n2/nn,nn,nn }  assuming no residuals in both divisions.
The module is a member of the package Plane10BasicTools ";

split::usage = " Syntax: Gb = split[ Kin , dims ] given a matrix K with dimensions  {n , n2}  reshape it
to block matrix with dimensions  from the list dims    assuming n == Plus@@dims.
The module is a member of the package Plane10BasicTools. ";


globalG::usage = "syntax: Show[globalG]  , wherein globalg may contain some graphics from debugging " ;    
globalAux::usage = "syntax:  globalAux   may contain some data from debugging " ;   
globalAux1::usage = "syntax:  globalAux1   may contain some data from debugging " ;      
globalAux2::usage = "syntax:  globalAux2   may contain some data from debugging " ;      
globalAux3::usage = "syntax:  globalAux3   may contain some data from debugging " ;      


(* ============================================== executables without usage are private ==================================================================================== *)
Begin["`Private`"]


numericQ[ expr_ ] := Module[ {a},  a = Flatten [{expr}];  FreeQ[ NumericQ[#]& /@ a, False]   ] ;

symbolQ[t_]:=\[Not]NumberQ[t];
symbolQ[t_?ListQ]:=MemberQ[(\[Not]NumberQ[#]&/@ Flatten[ t ] ), True] ;

DimensionsGlobOrig[mesh_,ListOfElementTypes_] :=  Module[{elements, xx, reduNodes,nnods, iList,elemsAta,typeList,nodeGlobalDofsList,nDim,typeDOFs,
                                                            nodeLocalDofsList,nel,a,b, aux,nelemAta, ae, dofs, globalPosition},
      {elements, xx, reduNodes} = mesh;               nnods = Length[xx];
      nel=Length[elements];                           nodeLocalDofsList=Array[0&,nel];
      typeDOFs=Array[0&,nel];                         nodeGlobalDofsList=Array[0&,nnods];

For[e = 1, e <= nel, e++,    (*  generates full DOFdescription = nodeLocalDofsList and  extracts   DOFlabels = typeDOFs  for each element e  *)
    nodeLocalDofsList[[e]]=getDOFsList[ ListOfElementTypes[[e]] ];   (* get typeDOFs = list2 = list of nnode nodal DOF-Labels *)
    typeDOFs[[e]]=nodeLocalDofsList[[e,2]];        (* typeDOFs[[e]] = List of list of DOF-labels in nodes of  the element e, e.g. {{1,2},{1,2},{1,2},{1,2}} for CPE4SRI *)
    If[Length[ typeDOFs[[e]] ]  != Length[elements[[e]]], Print["number of nodes in element ",e, " different than required by " , ListOfElementTypes[[e]]   ]; Abort[]; ];
    ];

 Print[ "nodal loop:", ProgressIndicator[  Dynamic[a/nnods]    ]  ] ; 
  For[a=1,a<=nnods,a++,                                               (* large loop for each global node a *)
    typeList ={};                                                     (* container  for all DOF-labels  at  a from docking elements  *)
    iList =Select[elements,MemberQ[#,a]&];                           (* iList =  elements docking to the node a  *)
    elemsAta =(Position[elements,#]&/@ iList ) // Flatten;           (* elemsAta = numbers of elements  docking to the node a    *)
    nelemAta =  Length[elemsAta];                                     (* number of elements docking to the node a *)
    Do[                                                               (* loop over all elements ed  docking to the  current  node a *)
        ae =  Position[ iList[[ed]], a ] [[1,1]] ;                   (* ae = local number of a  *)
        aux = typeDOFs[[ elemsAta[[ed]],  ae ]];                      (* list of DOF-labels of a  = list of DOF-labels of ae *)
        AppendTo[typeList,  aux  ];
       ,{ed,1,nelemAta}      ];
           dofs = DeleteDuplicates[Flatten[ typeList ] ]//Sort;                    (*  all DOF-labels  at  a from docking elements  unique and sorted *)
      globalPosition =  Sum[  Length[nodeGlobalDofsList[[b,1]]],  {b,1,a-1}]+1 ;  (* global DOF number of the first DOF of the node a *)
      nodeGlobalDofsList[[a]] = {dofs,  globalPosition};
   ]; (* next a *)
 nDim=Sum[Length[nodeGlobalDofsList[[b,1]]],{b,1,nnods}];
{nDim,nodeGlobalDofsList} ];


getDOFsList[ ElementType_]:=Module[{nodeLocalDofsList,nodeDofs},
   If[MemberQ[ {"CPE4R","CPE4SRI","CPE4EAS","CPE4HE","CAX4R","CAX4SRI"},ElementType], nodeLocalDofsList={{2,2,2,2},{{1,2},{1,2},{1,2},{1,2}},{1,3,5,7}}];
   If[MemberQ[ {"CPE8R","CPE8SRI","CAX8R","CAX8SRI"},ElementType],nodeLocalDofsList={{2,2,2,2,2,2,2,2},{{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2}},{1,3,5,7,9,11,13,15}}];
   If[MemberQ[ {"CPE9R","CPE9SRI","CAX9R","CAX9SRI"},ElementType],nodeLocalDofsList={{2,2,2,2,2,2,2,2,2},{{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2}},{1,3,5,7,9,11,13,15,17}}];
   If[MemberQ[ {"CPE3R","CPE3SRI","CAX3R","CAX3SRI"},ElementType],nodeLocalDofsList={{2,2,2},{{1,2},{1,2},{1,2}},{1,3,5}}];
   If[ElementType == "CPE4P" , nodeLocalDofsList={{1,1,1,1},{{8},{8},{8},{8}},{1,2,3,4}}];
   If[ElementType == "CPE8P" , nodeLocalDofsList={{1,1,1,1,1,1,1,1},{{8},{8},{8},{8},{8},{8},{8},{8}},{1,2,3,4,5,6,7,8}}];
   If[ElementType == "CPE3P" , nodeLocalDofsList={{1,1,1},{{8},{8},{8} },{1,2,3}}];         (* not tested yet *)
   If[ElementType == "CPE6P" , nodeLocalDofsList={{1,1,1,1,1,1},{{8},{8},{8},{8},{8},{8}},{1,2,3,4,5,6}}];  (* not tested yet *)
 If[ElementType == "Cu8p4w9", nodeLocalDofsList={{5,5,5,5,4,4,4,4,2},{{1,2,8,12,13},{1,2,8,12,13},{1,2,8,12,13},{1,2,8,12,13},{1,2,12,13},{1,2,12,13},{1,2,12,13},{1,2,12,13},{12,13}},{1,6,11,16,21,25,29,33,37}}];
nodeLocalDofsList];


flattenBlockMatrix[ K_] :=  Module[{i1, n1, a1, b1, i2, n2, a2, b2 , K2} ,
   {n1, n2, b1, b2} = Dimensions[K] ;
   K2 = Array[0 &, {n1*b1, n2*b2}];
   For[i1 = 1, i1 <= n1, i1++,
      For[i2 = 1, i2 <= n2, i2++,
        For[a1 = 1, a1 <= b1, a1++,
        For[a2 = 1, a2 <= b2, a2++,
         K2 [[   (i1 - 1) b1 + a1,     (i2 - 1) b2 + a2       ]]  =
         K [[  i1, i2, a1, a2   ]];
        ]]]];
   K2
];


splitToSquareBlocks[ Kin_ , nn_ ]   :=
  Module[{ mi, mj, from, to, i, j, fi, fj, ti, tj, K2, nBs, njBs} ,
   m =  Max[ Dimensions[Kin] ]; nBs = m/nn;
   from = (Range[nBs] - 1) *nn + 1; to =  from + ( nn - 1)   ;
   K2 = Array[{} &, {nBs, nBs}];
   For[i = 1, i <= nBs, i++,
      For[j = 1, j <= nBs, j++,
     fi = from[[i]]; ti = to[[i]];
     fj = from[[j]]; tj = to[[j]];
     K2[[i, j]] = Kin [[fi ;; ti, fj ;; tj  ]]  ;
      ]];
   K2
];


split[G_,dims_ ] := Module[{dimG, dimGb, Gb,  i,offsets},    (*  splits a  matrix to a  block matrix. Sizes of blocks are in the list dims *)
dimG = Plus@@dims; dimGb = Length[dims];
If[Dimensions[G] != {dimG,dimG}, Print["wrong dims=", dims ]; Abort[] ];
Gb =  Array[ 0 & , {dimGb,dimGb}];
offsets =  Table[ Plus@@( dims[[ 1;;i]] ) , {i,0,dimGb-1}];
Do[
      {io,jo} = offsets[[#]]& /@ {ib,jb};
      {id,jd} =    dims[[#]]& /@ {ib,jb} ;
    Gb[[ib,jb]] =  G[[ io+1;; io+id, jo+1;; jo+jd    ]] ;
,{ib,1,dimGb}, {jb,1,dimGb}];
Gb
];


End[]
EndPackage[ ];
$Context = "FEM`Plane10BasicTools`";


Print[ Style["You are in the context FEM`Plane10BasicTools` that provides: ",Bold] ];
Print["   DimensionsGlobOrig, getDOFsList
         flattenBlockMatrix, splitToSquareBlocks, split                                    (*manipulations with matrices*)
          numericQ  symbolQ       (* they work also for lists *)  
 "];
