(* ::Package:: *)

(*  user-defined routines for Plane10el.m
by A. Niemunis and I. Melikayeva 2013 -2020
*)


BeginPackage["FEM`Plane10U`"]


timeGlob::usage="global variable to be used in incremental calculations";

dtimeGlob::usage="global variable to be used in incremental calculations";

iincGlob::usage="global variable to be used in incremental calculations";

nincGlob::usage="global variable to be used in incremental calculations";

getUGaussInt::usage = "Syntax:    {maxG ,maxGredu ,maxGRHS} = getUGaussInt[ ListOfElementTypes[[e]] ]  a  user's function
		that defines the number of GP per dimension  for volume integ. for reduced integ and for integ. of RHS. 
         The module belongs to the Package Plane10U. ";

getUTraction::usage = "Syntax: {tx,ty} = getUTraction[e,edge,xxGP, normal] user's function which will be called
		for each element and for each of its edges. Argument normal (unit normal vector) may be used to define pressure. 
 The module belongs to the Package Plane10U.  ";

getUCload::usage="Syntax:  getUCload[ a ] = If[a== 12,{0, -10}, {0,0}, {0,0} ] defines  a concentrated load acting on node a 
                   This user's module  will be called for each node.  
 The module belongs to the Package Plane10U.";

getUDirichletBC::usage = "Syntax:   getUDirichletBC[xx_, a_, i_]   returns   { ifDirichlet, value}.
		A user's function. Given the current node number a at position xx and his DOF i this functions returns a pair:
		ifDirichlet is True if Dirichlet BC applies and value is the value of the field at a and i.
		The  coordinates  xx  of a are provided to ease the formulation of the conditions within getUDirichletBC to find BC.
		The value is  usually a constant  but it can be expressed as a function of    xx, aa, i   
 The module belongs to the Package Plane10U.";

getUElementType::usage = "Syntax:  getUElementType[xx,e] :=  Module[{}, String[CPE4SRI] ];   user's subroutine that assigns element type to the element.
	 the following types are possible since December 2020 
     elastostatic  plane strain:  CPE4SRI CPE8SRI CPE9SRI CPE3SRI      
     elastostatic  plane strain with  reduced integration:   CPE4R
     elastostatic axisymmetric CAX4SRI  CAX8SRI CAX9SRI CAX3SRI
     elastostatic exotic:   CPE4EAS     CPE4HE
     seepage plane:  CPE4P CPE8P  CPE3P CPE6P 
     This user's function can be extended to a list of conditional expressions, e.g. element type may depend on xx.
   The module belongs to the Package Plane10U.";

getUSeepageTensor::usage = "Syntax: getUSeepageTensor[e_, xx_, pp_] :=  0.0001*{{10,0},{0,1}} user's function for seepage coefficient
		(for negative pressure can be made proportional to saturation^3).   The module belongs to the Package Plane10U. " ;  

getUwaterSource::usage= "Syntax:  {U,W} = getUwaterSource[e, xx, pp ] defines the density of water volume rate Q for the equation w_{i,i} = Q    
       additional water per volume per second.  The pore pressure pp is from the previous  time increment.  The spatial integral of
        N *U *N  is the contribution to the LHS and   the spatial integral of   N *U  is the contribution to the RHS "; 		
		
		
getUStrain0::usage = "Syntax: getUStrain0[e ,xx ] :=   {0,0,0,0} user-defined function  for initial strain
		CPE elements takes the first 3 components only : {\[Epsilon]11,\[Epsilon]22,\[Gamma]12},
		CAX elements takes       all 4 components       : {\[Epsilon]rr,\[Epsilon]\[Theta]\[Theta],\[Epsilon]zz,\[Gamma]rz}, 
         The module belongs to the Package Plane10U.  ";

getUStress0::usage = "Syntax: getUStress0[e ,xx ] :=   {-10,-20,-10}*xx[[1]]  user-defined function  for initial  stress
		CPE elements takes the first 3 components only : {\[Sigma]11,\[Sigma]22,\[Sigma]12},
		CAX elements takes       all 4 components       : {\[Sigma]rr,\[Sigma]\[Theta]\[Theta],\[Sigma]zz,\[Tau]rz} 
       The module belongs to the Package Plane10U. ";

getUBodyForce::usage = "Syntax: getUBodyForce[e ,xx ] :=  {0, -10} User's function for the field of body forces.    The module belongs to the Package Plane10U.";

getUElasticPlaneStrainStiffness::usage = "Syntax: getUElasticPlaneStrainStiffness[e_, xx_] :=Emod/((1+nu)*(1-2*nu)){{1-nu,nu,0},{nu,1-nu,0},{0,0,(1-2*nu)/2}} \n\
		User's function for constitutive stiffness. Returns the elastic 4x4 stiffness  as follows
		Emod/((1 + nu)*(1- 2*nu)) {{1- nu,nu,nu,0}, {nu,1 - nu,nu,0}, {nu,nu,1-nu,0} {0,0,0,(1- 2*nu)/2}}";

getUElasticCAXStiffness::usage = "Syntax: getUElasticCAXStiffness[e_, xx_]  User's function for constitutive stiffness. Returns elastic stiffness 3x3.
       The module belongs to the Package Plane10U. ";

whereUGlueCoincidingNodes::usage = "Syntax:  whereUGlueCoincidingNodes[ a, {x, y}] := True;  generally  it can be a logical  function e.g.  y > x
		user's function for renumbering   nodes. alpha = a is the lower of two node numbers,
		Even few conditions need hours of checking for coincidence each node with each node will be tested. 
        Avoid things like y> 0.  Better are small closed regions  because they enable usage of option   withGlue \[Rule] True  in showMesh[] 
        The module belongs to the Package Plane10U. ";

getURegionFunction::usage = "getURegionFunction   is a pure function which defines  where to plot flow diagrams, and it should be defined e.g. like this
		getURegionFunction = Function[{x, y}, inPolyQ[ xxBlock, {x, y}]   ];
		The default definition is getURegionFunction = Function[{x, y}, True ];.
          The module belongs to the Package Plane10U.";
				
listOfPinPairsU::usage = "the name of a global variable, listOfPinPairsU = {{a1,b1} ,{a2,b2}, .... }
		containing the pairs of nodes which should be U-pinned, i.e. DOFs 1,2 will have identical values.
		  The module belongs to the Package Plane10U." ;

listOfPinPairsF::usage = "the name of a global variable,  listOfPinPairsF=  {{a1,b1} ,{a2,b2}, .... }
		containing the pairs of nodes which should be F-pinned, i.e. all common DOFs  will have identical values,
		see listOfPinPairsU, listOfMPCEquations.
         The module belongs to the Package Plane10U." ;

listOfMPCEquations::usage = "the name of a global variable,  listOfMPCEquations = { {{k1, a, i}, {k2,b,j} }, {k3,0,0} } ;
		list of triples for MPC equations:  k1 u_ai + k2 u_bj  + ... = k3 , wherein u=unknown field, a=node number, i=nodal DOF.
		The last triple (obligatory) should contain node number =0, (the third triple in example above), then k3  is interpreted as the RHS value.
          The module belongs to the Package Plane10U. ";

GaussInt::usage = " a list, for example {3,1,3}, with the number of Gauss points for full, reduced and edge - Integration  set by getGaussInt.
           The module belongs to the Package Plane10U. ";

nSetU::usage="a list of node sets to be invoked by nSet\[LeftDoubleBracket]i\[RightDoubleBracket].   The module belongs to the Package Plane10U.  "; 

elSetU::usage="a list of element sets to be invoked by elSet\[LeftDoubleBracket]i\[RightDoubleBracket].   The module belongs to the Package Plane10U.  ";  

regionUOutskirtNodes::usage=" The final mesh may be built from several partial meshes  {mesh1, mesh2}  generated from scratch. 
                      For each partial mesh a list of  edge nodes  is created  CCW  by  sortEdgeNodes called from  one of  generators  
----------------------------------
                       getCPE3Mesh     getCPE4Mesh    getCPE6Mesh    getCPE8Mesh  getCPE9Mesh
------------------------------------
                For each partial mesh a single list of edge nodes is  added to  regionUOutskirtNodes (also by  sortEdgeNodes). 
               In  mesh12 = AppendMeshes[mesh1, mesh2] the numbers of edge nodes  of the mesh2 are increased by Length[mesh1\[LeftDoubleBracket]2\[RightDoubleBracket]]
               Then the partial  the outskirt lists  from mesh1 and mesh2 are merged.   
               The CCW circulation over the common region mesh12  is lost. Renumbering of the merged  regionUOutskirtNodes.   
                due to removed  coinciding nodes is handled in  the module  mesh = RenumberMultipleCoincidingNodes[mesh12 ].                 
               The list of nodes of regions to be used in ContourPlot to prevents ugly  contours outside concave regions.
              The module belongs to the Package Plane10U. "  ; 

regionUSortedEdgeNodes::usage=" The final mesh may be built from several partial meshes  {mesh1, mesh2}  generated from scratch. 
                      For each partial mesh a list of nodes on four edges is created :  
                       {bottom, right, top, left } and appended  to the global list regionUSortedEdgeNodes.
                        
                       This all is done by  sortEdgeNodes called from  one of  generators  
----------------------------------
                       getCPE3Mesh     getCPE4Mesh    getCPE6Mesh    getCPE8Mesh  getCPE9Mesh
------------------------------------     
                       Edge nodes of partial meshes are appended  according to the sequence in which the partial meshes are created. 
                       If mesh1 was created before mesh2 then  
---------------  
                        regionUSortedEdgeNodes =  {  {bottom1, right1, top1, left1 },  {bottom2, right2, top2, left2 }   }  
-------------------
                        The module AppendMeshes[] may renumber some components of  regionUSortedEdgeNodes  but the above structure 
                        (related to the original partial meshes) will be preserved. 
                       The node numbers on each  side  are sorted  by  increasing coordinate x  (for bottom and top) or y  (for left and right) 
                        from xx (in particular the mid-side nodes).   
                        AppendMeshes will renumber some components of   regionUSortedEdgeNodes  but the 
                       The module belongs to the Package Plane10U. ";
                       



(* ============================================== executables are private ==================================================================================== *)
Begin["`Private`"]


getUGaussInt[ ElementType_]:=Module[ {GaussInt},
   If[MemberQ[ {"CPE4R","CPE4SRI","CPE4HE","CAXR","CAX4SRI"}, ElementType], GaussInt = {2,1,3}];
   If[ ElementType == "CPE4EAS"  , GaussInt = {3,1,3}];
   If[MemberQ[ {"CPE8R","CPE8SRI"}, ElementType], GaussInt = {3,1,3} ];
   If[MemberQ[ {"CAX8R","CAX8SRI"}, ElementType], GaussInt = {3,2,4} ];
   If[MemberQ[ {"CPE9R","CPE9SRI"}, ElementType],  GaussInt = {3,1,3} ];
   If[MemberQ[ {"CAX9R","CAX9SRI"}, ElementType],  GaussInt = {3,2,4} ];
   If[MemberQ[ {"CPE3R","CPE3SRI","CAX3R","CAX3SRI","CPE3P"}, ElementType],  GaussInt = {2,1,2} ];
   If[MemberQ[ {"CPE8P"}                           , ElementType],  GaussInt = {2,1,3} ];
   If[MemberQ[ {"CPE3P"}, ElementType],  GaussInt = {1,1,1} ];
   If[MemberQ[ {"CPE6P"}, ElementType],  GaussInt = {3,1,2} ];  (* for surface integration of triangles 3 means total number of GP otherwise in one direction *)
   If[ElementType == "CPE4P" ,  GaussInt = {2,1,2} ];
   If[ElementType == "Cu8p4w9",  GaussInt = {3,1,3}  ];
 GaussInt
  ];


(* dummy prototypes of user functions   *)

getUTraction[e_,edge_,xxGP_,normal_]:=Module[ {traction={0,0}},
 If[ e< 0  && edge==1  && xxGP=={-1,-1}, traction={0,0}];   traction ];

getUCload[a_]:=Module[{R = {0,0} },If[a<0,R={0.0,0.0}]; R];  (* user's function  *)


getUDirichletBC[xx_,a_,iDOF_]:= Module[{value =0, ifDirichlet=False },  (* user's function  *)
                             If[  xx[[2]] == 0 && iDOF==-1,  ifDirichlet = True ;  value=  0    ;       ];
                            { ifDirichlet, value}
  ];

getUElementType[xx_,e_] :=  Module[{},"CPE8P" ];  (* you can  write a function of coordinates and element number  *)

getUSeepageTensor[e_, xx_, pp_ ] := 0.01*{{1,0},{0,1}} ;   (* a prototype of the user's function, remove XXX to activate 
                                                  later  :=getPermeability[e , paramsVanGenuchten   ] {{1,0},{0,1}} ;   *)
getUwaterSource[e_, xx_, pp_ ] := {0,0} ;                                                    

getUStrain0[e_ ,xx_ ] := Module[{},{0,0,0,0}]  ;

getUStress0[ e_ ,xx_ ] :=  Module[{},{0,0,0,0}] ;

getUBodyForce[ e_ ,xx_ ] :=  Module[{},{0,0} ] ;

(* getUElasticConstants[e_, xx_] := Module[{}, { 100000.0,  0.0}  ];    *)

getUElasticPlaneStrainStiffness[ e_, xx_] :=   Module[{Emod=100000.0,  nu = 0.0},
                                                         Emod/((1 + nu)*(1 - 2*nu)) {{1 - nu, nu, 0}, {nu, 1 - nu, 0}, {0,   0, (1 - 2*nu)/2}}  ] ;
getUElasticCAXStiffness [ e_, xx_] :=
Module[{Emod= 10^5,nu=0.0}, Emod/((1 + nu)*(1- 2*nu)) {{1- nu,nu,nu,0}, {nu,1 - nu,nu,0}, {nu,nu,1-nu,0} {0,0,0,(1- 2*nu)/2}}   ] ;

whereUGlueCoincidingNodes[ a_, {x_, y_}] := Module[{}, a< 0 && y<100 ]; (* logical user's function called in RenumberMultipleCoincidingNodes*)

getURegionFunction  = Function[{x, y}, True ];     

(* dummy prototypes of user's global variables    *)

listOfPinPairsU = {} ;     (*  a list of pairs of nodes. in each pair DOFs 1,2 will have identical values   *)

listOfPinPairsF = {} ;    (*  a list of pairs of nodes. in each pair all common DOFs  will have identical values   *)

listOfMPCEquations={};

GaussInt={3,1,3};    (* maxG, maxGredu, maxGRHS    to be changed to a user's funciton  because different for CPE4 and CPE8 if combined in a mesh *)

 nSetU = Array[ 0 &, 20]; 
 
 elSetU = Array[ 0 &, 20]; 

regionUOutskirtNodes ={} ; 
regionUSortedEdgeNodes = {}; 





End[]
EndPackage[ ];
$Context = "FEM`Plane10U`";


Print[ Style["You are in the context FEM`Plane10U` with users-redefinable functions: ",Bold] ,"
		 getUGaussInt[ ListOfElementTypes[[e]] ];
		 getUTraction[e,  iedge];
         getUCload[a];
         getUDirichletBC[ xx, a, i];
         getUElementType[xx,e] :=  Module[{}, String[CPE4SRI] ];
         getUSeepageTensor[e_, xx_] := {{,},{,}};                                                                                                     (* 2x2 seepage tensor*)
         getUStrain0[e ,xx_ ] := {\!\(\*SubscriptBox[\"\[Epsilon]\", \"xx\"]\),\!\(\*SubscriptBox[\"\[Epsilon]\", \"yy\"]\),\!\(\*SubscriptBox[\"\[Gamma]\", \"xy\"]\)};     (*IC - strain*)
         getUStress0[e ,xx_ ] := {\!\(\*SubscriptBox[\"\[Sigma]\", \"xx\"]\),\!\(\*SubscriptBox[\"\[Sigma]\", \"yy\"]\),\!\(\*SubscriptBox[\"\[Tau]\", \"xy\"]\)};     (*IC - stress*)
         getUBodyForce[e ,xx_ ] :=  {\!\(\*SubscriptBox[\"f\", \"x\"]\),\!\(\*SubscriptBox[\"f\", \"y\"]\)};                                         (*body forces*)
         getUElasticPlaneStrainStiffness[e_, xx_] =  {{,,},{,,},{,,}};                                                                                (*3x3  elastic  2D stiffness*)
		 getUElasticCAXStiffness[e_, xx_];
         whereUGlueCoincidingNodes[ a, {x, y}] := x > y ;                                        (*logical whether to glue the meshes*)
         getURegionFunction",
				  Style[" and redefinable global variables:",Bold],"
		     GaussInt={maxG ,maxGredu ,maxGRHS};                                                    (*Gauss integration accuracy*)
         listOfPinPairsU = {{a1,b1}, { }, ...};                                                 (*BC - displacement pin*)
         listOfPinPairsF = {{a1,b1}, { }, ...};                                                 (*BC - pin with respect to all DOFs*)
         listOfMPCEquations = { {{k1, a1, i1}, {k2,a2,i2}, ...{0,0,0.02}} , { } , ...};         (*BC - MPC*)
         nSetU, elSetU, regionUOutskirtNodes, regionUSortedEdgeNodes                             (* any list of nodes or elements  *)
"];

