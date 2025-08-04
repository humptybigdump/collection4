(* ::Package:: *)

(*  Fe  By A. Niemunis and I. Melikayeva 2013 -2017
Installation:
1) go to the directory shown by the Mathematica's  global variable $UserBaseDirectory.   It should be something like
   C:\Dokumente und Einstellungen\xxx\Anwendungsdaten\Mathematica\   or   C:\Windows\xxx\Application Data\Mathematica\
   where 'xxx' is your user name  under windows
2) go deeper to the subdirectory \Applications\ and make a new directory  FEM there
3) copy this file (= Plane8el.m) to the new directory.
4) Begin a Mathematica session with:    Needs["FEM`Plane8el`"]


    15.06.2015 AN: usages added for many modules
               postProcessP works with options {scalingFactor -> .., nContours -> }
               DimensionsGlobOrig -  rewritten and optimized
    19.06.2015 AN:   modified, easier user's functions  getUDirichletBC, getUTraction
                     modified  imposeDirichletAlgebraically and element routines to work with new user's functions
                     simpliefied code in  canonicalFormOfMPCEquations:
                     rewritten calculateGlobalMatrices to include Assembling of RHS and Matrices   (no call to AssembleThisElement)
                     allowed to avoid  the usage of global variables KglobOrig and RglobOrig. These names are not obligatory
                     in the main notebook
     29.06.2015 out  and outEl are used thoughout as local variables
		 Spring 2017 getCPE6
Mesh[ ..... ]  = triangular mesh generation , showElement[ie,mesh] displays an individual element with global numbering
*)



BeginPackage["FEM`Plane9el`"] (*post processing for CPEP elements*)


u1::usage = "nodal displacement, symbolic variable which cannot be private ";
u2::usage = "nodal displacement, symbolic variable which cannot be private ";
T::usage = "nodal temperature, symbolic variable which cannot be private  ";
P::usage = "nodal pore pressure, symboli cvariable which cannot be private ";
g::usage = "nodal lagrange multiplier, symbolic variable which cannot be private ";

getUCload::usage="Syntax:  getUCload[ a ] = If[a== 12,{0, -10}, {0,0}, {0,0} ] defines  a concentrated load acting on node a";

getUStrain0::usage = "Syntax: getUStrain0[e ,xx ] :=   {0,0,0} user-defined function  for initial strain  ";

getUStress0::usage = "Syntax: getUStress0[e ,xx ] :=   {-10,-20,-10}*xx[[1]]  user-defined function  for initial  stress  ";

(* getUElasticConstants::usage = "Syntax: getUElasticConstants[e_, xx_] := { 1000.0,  0.0} user-defined function for matetial properties  " ;   *)
getUElasticPlaneStrainStiffness::usage = "Syntax: getUElasticPlaneStrainStiffness[e_, xx_] :=Emod/((1+nu)*(1-2*nu)){{1-nu,nu,0},{nu,1-nu,0},{0,0,(1-2*nu)/2}} \n\
User's function for constitutive stiffness. Returns elastic stiffness 3x3 ";

getUSeepageTensor::usage = "Syntax: getUSeepageTensor[e_, xx_] :=  0.0001*{{10,0},{0,1}} user's function for seepage coefficient \n \
 (for negative pressure make it proportional to saturation^3) " ;

getUBodyForce::usage = "Syntax: getUBodyForce[e ,xx ] :=  {0, -10} User's function for the field of body forces ";

whereUGlueCoincidigNodes::usage = "Syntax:  whereUGlueCoincidigNodes[ a, {x, y}] := True;  generally  it can be a logical  function e.g.  y > x  \n\
  user's function for renumbering   nodes. alpha = a is the lower of two node numbers, \n\
   Even few conditions need hours of checking for coincidence each node with each node will be tested ";

getUElementType::usage = "Syntax:  getUElementType[xx,e] :=  Module[{}, String[CPE4SRI] ];   usr's subroutine that assigns element type to the element. \n \
 the following types are possible CPE4R CPE3SRI CPE4SRI CPE8SRI CPE9SRI CPE4EAS CPE4HE CPE4P CPE8P (Cu8p4w9??) \n\
 This user's function can be extended to a list of conditional expressions  ";

getUGaussInt::usage = "Syntax:    {maxG ,maxGredu ,maxGRHS} = getUGaussInt[ ListOfElementTypes[[e]] ]  a  user's function  \n\
                   that defines the number of GP per dimension  for volume integ. for reduced integ and for integ. of RHS      " ;

getNshape4::usage = "Syntax: getNshape4[a, {x,e}]  returns the value shape function N_alpha (alpha = a)  of CPE4_  at dimensionless coords xi=x , eta = e ";

getNshape8::usage = "Syntax: getNshape8[a, {x,e}]  returns the value shape function N_alpha (alpha = a)  of CPE4_  at dimensionless coords xi=x , eta = e ";

getNshape9::usage = "Syntax: getNshape9[a, {x,e}]  returns the value shape function N_alpha (alpha = a)  of CPE4_  at dimensionless coords xi=x , eta = e ";

flattenBlockMatrix::usage = "Syntax: flattenBlockMatrix[K] given a block matrix K with dimensions  {n1, n2, b1, b2}  reshape it to dimensions {n1*b1, n2*b2 } ";

splitToSquareBlocks::usage = " Syntax: splitToSquareBlocks[ Kin , nn ] given a matrix K with dimensions  {n1, n2}  reshape it \n
to block matrix with dimensions {n1/nn, n2/nn,nn,nn }  assuming no residuals in both divisions ";

split::usage = " Syntax: split[ Kin , dims ] given a matrix K with dimensions  {n , n2}  reshape it \n
to block matrix with dimensions  from the list dims    assuming n == Plus@@dims   ";

getNshape4dd::usage = "Syntax:getNshape4dd[x, e]    returns  {shape, shapexi, shapeeta}  the value of all shape functions and all xi-derivatives \n\
  and all eta-derivatives  at dimensionless coordinates x=\[Xi] and e=\[Eta] of a 4-node element ";

getNshape8dd::usage = "Syntax:getNshape8dd[x, e]    returns  {shape, shapexi, shapeeta}  the value of all shape functions and all xi-derivatives \n\
  and all eta-derivatives  at dimensionless coordinates x=\[Xi] and e=\[Eta] of a 8-node element ";

getNshape9dd::usage = "Syntax:getNshape9dd[x, e]    returns  {shape, shapexi, shapeeta}  the value of all shape functions and all xi-derivatives \n
  and all eta-derivatives  at dimensionless coordinates x=\[Xi] and e=\[Eta] of a 9-node element ";

getNshape4ddHE::usage = "Syntax:getNshape4ddHE[x_,e_]  hierarchical element  shape functions and their derivatives wrt \[Xi] and \[Eta] at  \[Xi] = x and \[Eta] = e. \n
  A quick version   ";

getAllGPs::usage = "Syntax = getAllGPs[maxG_,  edge_: 0]  for all Guass points returns \n
     Coordinates \[Xi],\[Eta] of GP for 2D integration and the corresponding weights are obtained if edge == 0.  \n
      Coordinates  \[Xi],\[Eta]  for GP points on the edge number edge  can be obtained  specifying edge != 0  \n   ";

getCartD::usage = "Syntax =  getCartD[xx_, maxG_ ] returns  shape functions and their cartesian derivatives \n
with respect to x and y for CPE4 element. The returned structure is
 {Na, dNadx, dNady, dV}  wherein each component is a list of values for all GP (of length maxG^2) ";

getNadS::usage = "Syntax = getNadS[edge_, xx_, maxG_]  given the edge and  nodal coordinates  this surface integration returns:  {Na, dS}  with \n
   Na = a list of all shape functions for all GPs on the edge (dimensions of Nb are [maxG,4] or [maxG,8])
   dS = a list of dS for each Guass point, i.e. the dimension of dS is maxG " ;

getStiffSRI::usage = "Syntax =  getStiffSRI[e_, nodeDofsList_, xxe_,   {maxG_,  maxGredu_, maxGRHS_}]  \n
  returns  {allKK//flattenBlockMatrix, allR } i.e. the two dimensional stiffness matrix of the element and the RHS vector. \n
  This routine uses SRI = selectively red. plane strain vol. stiff 1GP. dev. stiff. 4GP  \n
  initial stress strain, body forces, various integration accuracies  \n
  for Kstiff and RHS are possible ";

getStiffR::usage = "Syntax =  getStiffR[e_, nodeDofsList_, xxe_,   {maxG_,  maxGredu_, maxGRHS_}, stabilFactor_:0.05]  \n
  returns  {allKK , allR } i.e. the two dimensional stiffness matrix of the element and the RHS vector. \n
  This routine uses  RI = reduced plane strain vol. stiff 1GP. dev. stiff. 4GP  \n
  initial stress strain, body forces, various integration accuracies  \n
  for Kstiff and RHS are possible ";

getStiffEAS::usage = "Syntax =  getStiffEAS[e_, nodeDofsList_, xxe_,   {maxG_,  maxGredu_, maxGRHS_}, maxE_:4] \n
  returns  {allKK , allR } i.e. the two dimensional stiffness matrix of the element and the RHS vector. \n
  This routine uses enhanced strain with maxE components. Plane strain elastic stiffness  is used. \n
  Various integration accuracies   for Kstiff and RHS are possible.  \n
  Initial strain is implemented by call to user's  getUStrain0[e,xxG] \n
   Initial stress is implemented by call to user's   getUStress0[e,xxG]  ";

getStiffHE::usage = "Syntax =  getStiffHE[e_, xxe_,   {maxG_,  maxGredu_, maxGRHS_}]  \n
  returns  {allKK , RHSR } i.e. the two dimensional stiffness matrix of the element and the RHS vector. \n
  This routine uses  hierarhical formulation with static condensation.    ";

 getStiffP::usage = "Syntax =  getStiffP[e_,nodeDofsList_,xxe_,{maxG_,  maxGredu_, maxGRHS_}] \n
  returns  {allKK , allR } i.e. the two dimensional stiffness matrix of the element and the RHS vector. \n
  This routine uses  gradient of the pore pressure (no displacements, no consolidation)  \n
  The seepage tensor is obtained by call to the user's  getUSeepageTensor[e,  (Plus @@ xxe)/nnode  ]   \n
  so that  Seepage properties are  evaluated at gravity centre of the element.
  The returned vector  allR  contains  RHS (only zeroes  possible i.e. only impermaeable boundary)  ";

getDOFsList::usage = " Syntax = getDOFsList[ ElementType_] returns nodeLocalDofsList with values dependent on the symbolic type of the element.   
 nodeLocalDofsList  ={list1,list2,list3}  consists of three lists, where list1 =  numbers of dofs in each node,  list2 =   lists of {labels} of DOFs in each node   
       list3 =  position of the first DOF  of the node  in the RHS of element. The  DOF-labels are  
1  - ux  (displacement)        2  - uy  (displacement)        3  - uz  (displacement)         
4  - \[Omega]xy  (rotation)           5  - \[Omega]yz  (rotation)           6  - \[Omega]zx  (rotation)            
7  - T    (temprature)         8  - p   (pore pressure)       (9-11)  - ND   (not defined)    
12 - wx   (water velocity)     13 - wy    (water velocity)    14 - wz    (water velocity)     
";

DimensionsGlobOrig::usage = " Syntax =  DimensionsGlobOrig[mesh_,ListOfElementTypes_]   
Returns  {nDim,nodeGlobalDofsList} = global dimension of RHS and list of labels of individual global nodes.
 The  DOF-labels are  
1  - ux  (displacement)        2  - uy  (displacement)        3  - uz  (displacement)         
4  - \[Omega]xy  (rotation)           5  - \[Omega]yz  (rotation)           6  - \[Omega]zx  (rotation)            
7  - T    (temprature)         8  - p   (pore pressure)       (9-11)  - ND   (not defined)    
12 - wx   (water velocity)     13 - wy    (water velocity)    14 - wz    (water velocity)    \n 
The list of labels  describes  the anatomy of the RHS (and stiffness).  
The purpose of the module is to determine  all DOF-labels required at the global node a. This can be done judgding by the  
DOFs attributed to this node by individual docking elements (depending on the type of each element: CPE4, CPE4P ...).   
Usually  the connected nodes will have the same DOFs in each element. It may happen, however, that  connecting     
elements of different type the global node must encompass different types of DOFs.    
 For a given global node  the labels of DOFs from all  docking  elements  are  collected.   
 The components of such list are made unique and everything is sorted.      
The labels from element is stored to  typeDOFs[[e]]  and then the unique list of labels is created  ";

 postProcessCPE  ::usage = "Syntax:    outEl = postProcessCPE[e_,  uue_ , xxe_, {maxG_,  maxGredu_, maxGRHS_}]
for  element  e  of type CPE (plane strain)  returns a list of maxG*maxG records each containing  ({xxG, uuG, epsilon , stress} // Flatten )
 namely: position, displacement, strain stress.
The list of element displacements is uue and the list of nodal coordinates is xxe.
 The returned matrix outEl is the list of nGP such records wherein nGP is the number of GP in the current element.   ";

 postProcessHE  ::usage = "Syntax:    outEl = postProcessHE[e_, uue_, xxe_,  {maxG_,  maxGredu_, maxGRHS_} ]
for  element  e  of type HE (plane strain)  returns a list of maxG*maxG records each containing  ({xxG, uuG, epsilon , stress} // Flatten )
 namely: position, displacement, strain stress.
The list of element displacements is uue and the list of nodal coordinates is xxe.
 The returned matrix outEl is the list of nGP such records wherein nGP is the number of GP in the current element.
  ";

postProcessEAS::usage = "Syntax  outEL =  postProcessEAS[e_, uue_, xxe_, {maxG_,  maxGredu_, maxGRHS_}, maxE_:4]  
for  element  e  of type EAS (enhanced assumed plane strain)  returns a list of maxG*maxG records each containing
({xxG, uuG, epsilon , stress} // Flatten )  namely: position, displacement, strain stress. All stresses are identical.
The list of element displacements is uue and the list of nodal coordinates is xxe.
maxE is the number of enhanced strain components.
The returned matrix outEl is the list of nGP such records wherein nGP = maxG * maxG is the number of GP in the current element.   ";

postProcessCPEP  ::usage = "Syntax:   outEl = postProcessCPEP[e_,  ppe_ ,scalingF_, xxe_, {maxG_,  maxGredu_, maxGRHS_}] for each GP of  a
   given a  CPEP  element  number e  (stationary water flow) returns a list of records  {x,y,vx,vy} =  {xxG , vw } // Flatten  namely:
the coordinates of the  position of GP and the components of the seepage velocity vector.
The list of element pore pressures is ppee and the list of nodal coordinates is xxe.
   The returned matrix outEl is the list of nGP such records, wherein nGP = maxGredu*maxGredu is the number of GP in the current element.
    ";

postProcessU::usage = "Syntax: out = postProcessU[mesh_, ListOfElementTypes_, Uglobsol_, Loads_,   nodeGlobalDofsList_]
For each element element e in turn the postProcessCPE or  postProcessHE   postProcessEAS is called
depending on the type of element from ListOfElementTypes[[e]].
The results go to variable outEl  which is appended (via Join) to the local variable out.
Each line in out corresponds to a single GP. Finally out is returned.
";

getCPE3Mesh::usage = " Syntax:  getCPE3Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_}, splitMethod_:1, OptionsPattern[] ] returns
a piece of mesh  i.e. {elements,xx,{}} with CPE3 elements ";

 getCPE4Mesh::usage = " Syntax:  getCPE4Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_}, OptionsPattern[] ] returns
a piece of mesh i.e. {elements,xx,{}} with CPE4 elements ";

getCPE6Mesh::usage = "Syntax: getCPE6Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_},   splitMethod_:1,  OptionsPattern[] ] returns
a piece of mesh  i.e. {elements,xx,{}} with CPE6 elements ";


 getCPE8Mesh::usage = " Syntax:  getCPE8Mesh[xxBlock_,{ndivX_, qdivX_}, {ndivY_, qdivY_},  OptionsPattern[] ] returns
a piece of mesh i.e. {elements,xx,{}} with CPE8 elements ";

 getCPE9Mesh::usage = " getCPE9Mesh[xxBlock_,{ndivX_, qdivX_}, {ndivY_, qdivY_},   OptionsPattern[] ] returns
a piece of mesh i.e. {elements,xx,{}} with CPE9 elements ";

 AppendMeshes::usage = "Syntax: AppendMeshes[mesh1_, mesh2_] appends two pieces of mesh  ";

 RenumberMultipleCoincidingNodes::usage = "Syntax: RenumberMultipleCoincidingNodes[mesh_ ]  removes  nodes with identical coordinates  \n\
   (usually used after AppendMeshes[mesh1_, mesh2_]).  Before removing one of coinciding nodes a user's function is called  \n\
    whereUGlueCoincidigNodes[ a,  xx[[a]]  ]. It is a logical function which returns False where coinciding nodes must  \n\
   remain (for example for contact surface of for impermeable wall in CPE4P). The mesh  consists of three parts:      \n\
	 {elements,xx,reduNodes} = mesh.   \n\
    The function  RenumberMultipleCoincidingNodes[] modifies the elements (i.e. the connectivity table)  but it does not modify the list xx  of nodal coordinates.  \n\
    The numbers of removed nodes are appended to the list reduNodes  ";

 showMesh::usage = "Syntax:  showMesh[ {elements_, xx_ , redu_}, OptionsPattern[] ]   \n\
                     plots the mesh with default Options  { nodeLabels -> False, elementLabels -> False}";

showElement::usage = "Syntax:  showElement[mesh_, ie_,   OptionsPattern[] ] plots a single element number ie and its nodes   \n\
using default Options  elementLabels -> True, nodeLabels -> True  GaussPoints -> {{}}.   \n\
For triangle elements  (CPE3, CPE6) only corners with {L1,L2,L3} will be used as shaped functions.   \n\
For rectancular elements  4,8, or 9 shapes are used  \n\
You must have a mesh. If you have just one elemement with local numbering  and coordinates xxe you must construct a miniMesh = { {{1,2,3,4,5,6}} , xxe, {}  }  " ;

gaussPoints::usage="syntax gaussPoints -> {{}} is a list  of integration  points to be plotted by showElement "  ;
noRigid::usage="syntax noRigid -> False is a list  of integration  points to be plotted by showElement "  ;

 showElementEigenmode::usage=" showElementEigenmode[mesh_, ie_, Kel_, imode_, OptionsPattern[]]  plots the Eigenmode  imode from the stiffness matrix Kel  \n\
 the only  option is  noRigid -> False. If you set it to True then  dyads of three ridid movements  will be added to Kel. This can be used to plot
the eigenmode corresponding to the lowest eigenvalue (apart from rigid movement) by choosing imode = -1  ";



 assignElementType::usage = "Syntax: assignElementType[mesh_]  returns  ListOfElementTypes  with element types for each element in mesh  \n\
  Each element type is a string, e.g.  'CPE4SRI' . The assigments are performed calling user's function getUElementType[xx,e] :=  Module[{}, String[CPE4SRI] ]; \n\
  which returns e.g.  String[CPE4SRI]  ";

 canonicalFormOfMPCEquations::usage = "Syntax: canonicalFormOfMPCEquations[mesh_,nodeGlobalDofsList_] returns  allMPCEquations  which is a list of records.   \n\
    Each record  is a list of triples,    { {k1, a, i}, {k2,b,j}, {k3,0,0} }  i.e. it consist of one of more triples   {k , a, i} denoting    \n\
     coefficient  k  at  DOF i of node a  in equation.   The last triple (obligatory) has the node number =0, as in the third triple here, then k3  \n\
    is interpreted as the RHS value, i.e.  the above record corresponds to the equation  k1 u_ai + k2 u_bj  + ... = k3. \n\
     The canonical form is the one used by  listOfMPCEquations.   Other constraints  (DirichletBC, listOfPinPairsF,  listOfPinPairsU) \n\
     will be converted to the records of listOfMPCEquations (as special cases)  and appended to it output as allMPCEquations. \n\
     If two MPC are applied to the same nodes and to the same DOFs then: if the sequence of nodes and all coefficients  are identical then double MPC will be \n\
     removed otherwise they will be ''added''   ";

listOfPinPairsU::usage = "the name of a global variable, listOfPinPairsU = {{a1,b1} ,{a2,b2}, .... }  \n\
       containing the pairs of nodes which should be U-pinned, i.e. DOFs 1,2 will have identical values"  ;

listOfPinPairsF::usage = "the name of a global variable,  listOfPinPairsF=  {{a1,b1} ,{a2,b2}, .... }  \n\
         containing the pairs of nodes which should be F-pinned, i.e. all common DOFs  will have identical values, \n\
        see listOfPinPairsU, listOfMPCEquations" ;

listOfMPCEquations::usage = "the name of a global variable,  listOfMPCEquations = { {{k1, a, i}, {k2,b,j} }, {k3,0,0} } ;    \n\
 list of triples for MPC equations:  k1 u_ai + k2 u_bj  + ... = k3 , wherein u=unknown field, a=node number, i=nodal DOF .  \n\
 The last triple (obligatory) should contain node number =0, (the third triple in example above), then k3  is interpreted as the RHS value ";

getUDirichletBC::usage = "Syntax:    getUDirichletBC[xx_, a_, i_]   returns   { ifDirichlet, value}.   \n\
 A user's function. Given the current node number a at position xx and his DOF i this functions returns a pair: \n\
  ifDirichlet is True if Dirichlet BC applies and value is the value of the field at a and i. \n\
  The  coordinates  xx  of a are provided to ease the formulation of the conditions within getUDirichletBC to find BC. \n\
  The value is  usually a constant  but it can be expressed as a function of    xx, aa, i  ";

penalizeConstraints::usage = "Syntax: penalizeConstraints[mesh_,KKorig_,RRorig_,unknownsGlobOrig_,{nDim_,nodeGlobalDofsList_},allMPCEquations_, penalty_:10^10. ] ";

calculateGlobalMatrices::usage = "Syntax: calculateGlobalMatrices[mesh_, Loads_,   ListOfElementTypes_, {nDim_,nodeGlobalDofsList_}] \n\
 returns  {Kglob ,RglobOrig,unknownsGlob}  for the solver.  \n\
Firstly,  the vector symbolic  DOFs  of unknowns  {u1[1],u2[1], u1[2], ... } = unknownsGlob is calculated.  
 DOFs of each subsequent node are selected judging by nodeGlobalDofsList[[a,1]] and  appended.  
Note that each nodal record  nodeGlobalDofsList[[a]]  = {dofs,  globalPosition} contains:  
 dofs = list of numbers of DOFs and globalPosition =  position of the first DOF in the RHS.  
Secondly concentrated loads will be applied to RHS. \n\
 Thirdly constructors of all elements are called. They return stiffness and contributions to the nodal forces from distrubuted loads (including tractions).  
 KglobOrig  RglobOrig at initialized  locally inside  calculateGlobalMatrices.   \n\
 The contributions   RR to the RHS from elements are aggregated to  RglobOrig  in a double loop over all nodes and their DOFS.      
  The contributions  KK  to the stiffness  from elements are aggregated to   KglobOrig   in a quadruple loop over all node pairs   
 and their DOFs pairs.  ";

getUTraction::usage = "Syntax:    {tx,ty}  =   getUTraction[e_, edge_ ] user's function which will be called
for each element and for each its edges. The logical respose  ifTraction = True if a traction is defined and False otherwise.
 The second part of the response is the traction vector (constant on the edge) ";

imposeDirichletAlgebraically::usage = "Syntax:: imposeDirichletAlgebraically[mesh_,KKorig_,RRorig_,unknownsGlobOrig_,{nDim_,nodeGlobalDofsList_},allMPCEquations_]  
returns {Kglob, Rglob, unknowns}  i.e. the  modified stiffness,  the modified RHS and modified unknowns. The modification is the extension of    
the initial  ,KKorig_,RRorig_,unknownsGlobOrig_ according to the method with Lagrange multipliers. A saddle matrix Kglob has  
the structure Kglob = {{KKorig,BT },{B,0}}.  Zhe extended system  can be solved with  
usual Mma solver, prowided the extension NullSpace[BT] does not exist.  ";


solveGlobalSystem::usage = "Syntax:  {UglobSol,PSol,GammaSol} = solveGlobalSystem[Kglob_,Rglob_,unknowns_]  
calls  solu= Solve[Kglob.unknowns == Rglob, unknowns] [[1]].  
The unknowns is a simple list\.b4. Its components are  converted to strings and put to unkString. This list  
is divided into types: U1unk,U2unk,..,Punk,..Gunk  and then the solu rules are applied to individual type-lists with  
 results going to  U1Sol, U2Sol, .. PSol,...GSol.  It is assumed that   U1Sol and U2Sol  have the same length and can  
be combined to  UglobSol  = {{U1,U2}_1 ,{U1,U2}_2, ... }. The pairs   ()_1, ()_2 do  not necessarily correspond to nodes 1,2,...  
PSol is a list of hydraulic potentials  {P_1, P_2, ...}  not necessarily   at nodes 1,2,..  
GammaSol is a list of Lagrange multipliers which are added  as g[i] to the vector of unknowns  
In the Lagrange method, i.e.  if imposeDirichletAlgebraically[] and not penalizeConstraints[]  is chosen.  
The values g[i] are reactions to constraints. Other components like Omega12Sol,Omega23Sol,... W1Sol,W2Sol,.. are  not output as yet.  
 ";




postProcessP::usage = "Syntax:  postProcessP[mesh_, ListOfElementTypes_, PGlobsol_, Loads_,   nodeGlobalDofsList_,   OptionsPattern[] ]  
The following options are  are set by default  {scalingFactor -> 1, nContours -> 40};  
A loop  calls  outEl= postProcessCPEP[e,...]  for all elements  and the global list out is composed from outEl for velocities.  
Each record contains {x,y,v1,v2} at a single GP. \n\
The first  graphics  g1  is a  ListContourPlot  of triples  extracted from    xx  and PGlobSol, i.e. assuming all nodes have pore pressure.  
The second graphics  g2  consists of the arrowheads of seepage velocity calculated by  postProcessCPEP[e,...].  
It is recommended to plot just a single vector per element i.e. set maxG=1 in  the  triple GaussInt.  
";


 plotPostProcessU ::usage = "Syntax:  gg= plotPostProcessU[mesh_,Uglobsol_,outputGl_,FieldNumber_, scalingFactor_: 1]  
 obtains coordinates of  nodes plus their displacements  {x,y,ux,uy} = Transpose[ outputGl] [[1;;4]] ; 
 and a scalar field outputGl[[FieldNumber]]  to be contour-plotted  over deformed mesh.  
Returns graphics.  ";


calculateUglobSolInNode::usage = "Syntax:  {ux,uy} = calculateUglobsolInNode[a_, mesh_, nodeGlobalDofsList_ ]  
 given a node number a the function returns its displacement from the solution vector UglobSol  considered as a global variable.  
UglobSol[[a]] will not work if there are removed  reduNodes  smaller than a.  ";




(* ============================================== executables are private ==================================================================================== *)
Begin["`Private`"]



getNshape4[a_, {x_,e_}] :=  { 1/4 (1 - e) (1 - x),  1/4 (1 - e) (1 + x), 1/4 (1 + e) (1 + x),  1/4 (1 + e) (1 - x)}[[a]] //N;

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
] ;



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
getNshape4ddHE[x_,e_] :=
  Module[ {shape, shapexi, shapeeta} ,
  shape =  {1/4 (-1+ e) (-1+ x),-(1/4) (-1+ e) (1+ x),1/4 (1+ e) (1+ x),-(1/4) (1+ e) (-1+ x),-(1/4) Sqrt[3/2] (-1+ e) (-1+ x^2),1/4 Sqrt[3/2] (-1+ e^2) (1+ x),1/4 Sqrt[3/2] (1+ e) (-1+ x^2),-(1/4) Sqrt[3/2] (-1+ e^2) (-1+ x),-(1/4) Sqrt[5/2] (-1+ e)  x (-1+ x^2),1/4 Sqrt[5/2]  e (-1+ e^2) (1+ x),1/4 Sqrt[5/2] (1+ e)  x (-1+ x^2),-(1/4) Sqrt[5/2]  e (-1+ e^2) (-1+ x),-(1/16) Sqrt[7/2] (-1+ e) (1-6  x^2+5  x^4),1/16 Sqrt[7/2] (1-6  e^2+5  e^4) (1+ x),1/16 Sqrt[7/2] (1+ e) (1-6  x^2+5  x^4),-(1/16) Sqrt[7/2] (1-6  e^2+5  e^4) (-1+ x),-((3 (-1+ e)  x (3-10  x^2+7  x^4))/(16 Sqrt[2])),(3  e (3-10  e^2+7  e^4) (1+ x))/(16 Sqrt[2]),(3 (1+ e)  x (3-10  x^2+7  x^4))/(16 Sqrt[2]),-((3  e (3-10  e^2+7  e^4) (-1+ x))/(16 Sqrt[2])),-(1/32) Sqrt[11/2] (-1+ e) (-1+15  x^2-35  x^4+21  x^6),1/32 Sqrt[11/2] (-1+15  e^2-35  e^4+21  e^6) (1+ x),1/32 Sqrt[11/2] (1+ e) (-1+15  x^2-35  x^4+21  x^6),-(1/32) Sqrt[11/2] (-1+15  e^2-35  e^4+21  e^6) (-1+ x),(-1+ e^2) (-1+ x^2),(-1+ e^2)  x (-1+ x^2), e (-1+ e^2) (-1+ x^2),1/2 (-1+ e^2) (1-4  x^2+3  x^4), e (-1+ e^2)  x (-1+ x^2),1/2 (1-4  e^2+3  e^4) (-1+ x^2)};
  shapexi = {1/4 (-1+ e),(1- e)/4,(1+ e)/4,1/4 (-1- e),-(1/2) Sqrt[3/2] (-1+ e)  x,1/4 Sqrt[3/2] (-1+ e^2),1/2 Sqrt[3/2] (1+ e)  x,-(1/4) Sqrt[3/2] (-1+ e^2),-(1/4) Sqrt[5/2] (-1+ e) (-1+3  x^2),1/4 Sqrt[5/2]  e (-1+ e^2),1/4 Sqrt[5/2] (1+ e) (-1+3  x^2),-(1/4) Sqrt[5/2]  e (-1+ e^2),-(1/4) Sqrt[7/2] (-1+ e)  x (-3+5  x^2),1/16 Sqrt[7/2] (1-6  e^2+5  e^4),1/4 Sqrt[7/2] (1+ e)  x (-3+5  x^2),-(1/16) Sqrt[7/2] (1-6  e^2+5  e^4),-((3 (-1+ e) (3-30  x^2+35  x^4))/(16 Sqrt[2])),(3  e (3-10  e^2+7  e^4))/(16 Sqrt[2]),(3 (1+ e) (3-30  x^2+35  x^4))/(16 Sqrt[2]),-((3  e (3-10  e^2+7  e^4))/(16 Sqrt[2])),-(1/16) Sqrt[11/2] (-1+ e)  x (15-70  x^2+63  x^4),1/32 Sqrt[11/2] (-1+15  e^2-35  e^4+21  e^6),1/16 Sqrt[11/2] (1+ e)  x (15-70  x^2+63  x^4),1/32 Sqrt[11/2] (1-15  e^2+35  e^4-21  e^6),2 (-1+ e^2)  x,(-1+ e^2) (-1+3  x^2),2  e (-1+ e^2)  x,2 (-1+ e^2)  x (-2+3  x^2), e (-1+ e^2) (-1+3  x^2),(1-4  e^2+3  e^4)  x};
  shapeeta = {1/4 (-1+ x),1/4 (-1- x),(1+ x)/4,(1- x)/4,-(1/4) Sqrt[3/2] (-1+ x^2),1/2 Sqrt[3/2]  e (1+ x),1/4 Sqrt[3/2] (-1+ x^2),-(1/2) Sqrt[3/2]  e (-1+ x),-(1/4) Sqrt[5/2]  x (-1+ x^2),1/4 Sqrt[5/2] (-1+3  e^2) (1+ x),1/4 Sqrt[5/2]  x (-1+ x^2),-(1/4) Sqrt[5/2] (-1+3  e^2) (-1+ x),-(1/16) Sqrt[7/2] (1-6  x^2+5  x^4),1/4 Sqrt[7/2]  e (-3+5  e^2) (1+ x),1/16 Sqrt[7/2] (1-6  x^2+5  x^4),-(1/4) Sqrt[7/2]  e (-3+5  e^2) (-1+ x),-((3  x (3-10  x^2+7  x^4))/(16 Sqrt[2])),(3 (3-30  e^2+35  e^4) (1+ x))/(16 Sqrt[2]),(3  x (3-10  x^2+7  x^4))/(16 Sqrt[2]),-((3 (3-30  e^2+35  e^4) (-1+ x))/(16 Sqrt[2])),1/32 Sqrt[11/2] (1-15  x^2+35  x^4-21  x^6),1/16 Sqrt[11/2]  e (15-70  e^2+63  e^4) (1+ x),1/32 Sqrt[11/2] (-1+15  x^2-35  x^4+21  x^6),-(1/16) Sqrt[11/2]  e (15-70  e^2+63  e^4) (-1+ x),2  e (-1+ x^2),2  e  x (-1+ x^2),(-1+3  e^2) (-1+ x^2), e (1-4  x^2+3  x^4),(-1+3  e^2)  x (-1+ x^2),2  e (-2+3  e^2) (-1+ x^2)};
   {shape, shapexi, shapeeta} // N  ];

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
   x = xx[[ maxG ]] ; w = ww[[ maxG ]];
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



getCartD[xx_, maxG_ ] := Module[  {nnode,xi, eta, x, y, Na, dNadxi, dNadeta, dxdxi, dydxi, dxdeta, dydeta,
    jacobian, detJacobian, dxidx, dxidy, detadx, detady, dNadx, dNady,  dV, weightGP, allGP , iG },
   nnode= Length[xx];
   Na = Array[0&, maxG^2];    dNadx = Array[0&, maxG^2];    dNady = Array[0&, maxG^2];   dV = Array[0&, maxG^2];
   {x, y} = Transpose[xx]   ;
   allGP =  getAllGPs[maxG] ;
   For[iG = 1, iG <= maxG^2, iG++,
    {{xi, eta}, weightGP} = allGP[[iG]] ;
    If[nnode==3 && maxG <=6 , {Na[[iG]], dNadxi, dNadeta} =  getNshape3dd[xi, eta ] ];
    If[nnode==4 && maxG <=6 , {Na[[iG]], dNadxi, dNadeta} =  getNshape4dd[xi, eta ] ];
    If[nnode==4 && maxG > 6, {Na[[iG]], dNadxi, dNadeta} = (getNshape4ddHE[ xi, eta ]) ];  (* all 30  Na functions for hierarchic element *)
    If[nnode==8, {Na[[iG]], dNadxi, dNadeta} =  getNshape8dd[xi, eta ] ];
    If[nnode==9, {Na[[iG]], dNadxi, dNadeta} =  getNshape9dd[xi, eta ] ];
    dxdxi = dNadxi[[1;;nnode]].x;   dydxi = dNadxi[[1;;nnode]].y;       (* sum over all nodes a *)
    dxdeta = dNadeta[[1;;nnode]].x; dydeta = dNadeta[[1;;nnode]].y;     (* works for hierarchical but not sub/superparametric elements *)
    jacobian = {{dxdxi, dydxi}, {dxdeta, dydeta}};
    detJacobian = Det[jacobian];
    {{dxidx, detadx}, {dxidy,    detady}} = {{dydeta, -dydxi}, {-dxdeta, dxdxi}}/  detJacobian;   (*   derivative  d xi / d x  *)
    dNadx[[iG]] =  dNadxi*dxidx + dNadeta*detadx;
    dNady[[iG]] =  dNadxi*dxidy + dNadeta*detady;
    dV[[iG]] = weightGP*detJacobian;
    ];         (* for sub/superparametric elements would be better to return { Na, dV , Inverse[jacobian]}
                   and calc. outside   {dNadx, dNady}  =   iJ.Transpose[ {dNadxi, dNadeta} ] //Transpose   *)
   {Na, dNadx, dNady, dV}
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
  {Na, dS}  (*   Na[[iG, a]], ds[[iG]], iG=1,2,3  and a = 1,2,...30 *)
    ] ;


getStiffSRI[e_, nodeDofsList_, xxe_,  {maxG_,  maxGredu_, maxGRHS_}] :=
    Module[{xxG,  bodyforce, Estiff, a, b, Na, dNadx, dNady, dV, B,
    allR, iG, i, allKK, nnode, EstiffVol, EstiffDev, maxG1, edge,  Nb, dS, aList,
    Rtr,  NaALLR, dNadxALLR, dNadyALLR, dVAllR, NaALL,  dNadxALL, dNadyALL, dVAll, NbALL, dSALL, aux, aux1, aux2},
   nnode = Length[xxe];
   B = Array[0 &, {nnode, 3, 2}];
   allKK=Table[Table[0,{k,1,nodeDofsList[[a]]},{l,1,nodeDofsList[[b]]}] , {a,1,nnode},{b,1, nnode}];
   allR=Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];  Rtr = Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];
   bodyforce = getUBodyForce[e,  (Plus @@ xxe)/nnode  ];  (* evaluate body force at gravity centre of the element *)
   Estiff = getUElasticPlaneStrainStiffness[e,  (Plus @@ xxe)/nnode] ;

   EstiffVol = Outer[Times, (Estiff.{1, 1, 0}), {1, 1, 0}]/2.0;  EstiffDev = Estiff - EstiffVol;  (* split el. stiffness *)
  (*    allKK with EstiffDev from surface integration over all GP     *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];  (* all results  like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)
   For[iG = 1, iG <= maxG*maxG, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  } , {a,nnode}];
     Do[  allKK[[ a, b]] +=   dV *Transpose[ B[[a]]   ].EstiffDev. B[[b]], {a, nnode},{b,nnode}];
     ]; (*iG*)
   (*allKK with EstiffVol from surface integration over reduced GP *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxGredu];  (* all results  like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)
  For[iG = 1, iG <= maxGredu*maxGredu, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  } , {a,nnode}];
     Do[  allKK[[ a, b]] +=   dV *Transpose[ B[[a]]   ].EstiffVol. B[[b]], {a,nnode},{b,nnode}] ;
     ]; (*iG*)
   (* surface integration of RHS from bodyforces initial strain and initial stress over maxGRHS*maxGRHS GP  *)
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxGRHS];  (* all results  like NaAll[[ iG, a ]]  except for  dVAll[[ iG ]]   *)
   For[iG = 1, iG <= maxGRHS*maxGRHS, iG++,
    {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
      xxG =  Na. xxe;
     Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],   dNadx[[a]]  }  } , {a,nnode}];
      Do[  allR[[a]] +=    dV*(Transpose[B[[a]]].Estiff.    getUStrain0[e,xxG]  ) -
                         dV*(Transpose[B[[a]]]. getUStress0[e,xxG]) + dV*Na[[a]]* bodyforce, {a,nnode}];
     ]; (*iG*)
   (*   integration of traction  over edges. Traction is constant over the edge and obtained from user's routine getUTraction  *)
   For[  edge = 1, edge <= 4, edge++,
    If[Length[xxe] == 4,   aList = { {1, 2} , {2, 3}, {3, 4}, {4, 1}}[[edge]] ];
    If[Length[xxe] >=  8,   aList = { {1, 5, 2} , {2, 6, 3}, {3, 7, 4}, {4, 8, 1}}[[edge]]  ];
     {NbALL, dSALL} = getNadS[edge, xxe, maxGRHS];
      For[ iG = 1, iG <= maxGRHS, iG++,
      {Nb, dS} = {NbALL, dSALL}[[All,iG]];
       For[a = 1 , a <= Length[aList], a++,
        Rtr[[  aList[[a]]   ]] +=    Nb[[   aList[[a]]  ]]* getUTraction[e,edge]*dS ;
        ]; (* a *);
      ] ;  (* for iG on the edge loop *);
    ];  (* for edge loop *) ;
   allR = Flatten[allR + Rtr];
   {allKK//flattenBlockMatrix, allR }
   ];

getStiffR[e_, nodeDofsList_, xxe_,  {maxG_,  maxGredu_, maxGRHS_}, stabilFactor_:0.05 ] :=
  Module[{xxG,   bodyforce, Estiff, a, b, Na, dNadx, dNady, dV, B,
    Bst, g, hs = {1, -1, 1, -1, 0, 0, 0, 0, 0},    allR, iG, i, allKK,  allKKst, nnode,
    Estiffst, edge, Nb, dS,  aList, Rtr,  dSALL,    NaALL, dNadxALL, dNadyALL, dVAll,h},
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
    Do[ allR[[a]] += dV*(Transpose[B[[a]]].Estiff.getUStrain0[e,xxG]) -dV*(Transpose[B[[a]]]. getUStress0[e,xxG]) +  dV*Na[[a]]* bodyforce, {a,nnode}];
    ]; (*iGR*)
   (* contributions to RHS (=allR)  from tractions calculated by user's routine getUTraction[e,edge] *)
   For[  edge = 1, edge <= 4, edge++,
    If[Length[xxe] == 4,   aList = { {1, 2} , {2, 3}, {3, 4}, {4, 1}}[[edge]] ];
    If[Length[xxe] >=  8,   aList = { {1, 5, 2} , {2, 6, 3}, {3, 7, 4}, {4, 8, 1}}[[edge]]  ];
    {NaALL, dSALL} = getNadS[edge, xxe, maxGRHS];
    For[ iG = 1, iG <= maxGRHS, iG++,
      {Nb, dS} =   {NaALL, dSALL}[[All,iG]];
       Do[ Rtr[[  aList[[a]]   ]] +=  Nb[[   aList[[a]]]  ]* getUTraction[e,edge]*dS  ,{a,1, Length[aList]}];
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
    NaALLR, dNadxALLR, dNadyALLR, dVAllR, NbALL, dSALL, auxXX, aux1XX,  aux2XX},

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
    A += Transpose[BB]. Estiff. getUStrain0[e,xxG]*dV -  dV*Transpose[BB]. getUStress0[e,xxG] ;
    Ab +=  Transpose[Ma]. Estiff.getUStrain0[e,xxG]*dV - dV*Transpose[Ma]. getUStress0[e,xxG] ;
    Do[ Rb[[a]] +=  dV*Na[[a]]* bodyforce, {a,nnode}];
    ] ; (* iGR *)
   A -=  Transpose[LL].Inverse[DD].Ab;                 (* static condensation *)
   (* integration of contributions to the RHS (=allR) from user's routine getUTraction *)
   For[  edge = 1, edge <= 4, edge++,
     aList = { {1, 2} , {2, 3}, {3, 4}, {4, 1}}[[edge]];
     {NbALL, dSALL} = getNadS[edge, xxe, maxGRHS];
      For[ iG = 1, iG <= maxGRHS, iG++,
      {Nb, dS} =   {NbALL, dSALL} [[All,iG]];
       Do[ Rtr[[  aList[[a]]   ]] +=   Nb[[   aList[[a]] ]]* getUTraction[e, edge]*dS, {a,1, Length[aList]}] ;
      ] ;  (* for iG on the edge loop *);
    ];  (* for edge loop *) ;
   allR = Partition[A, 2] + Rtr + Rb;
   {KK  , allR //Flatten}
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
    Ab     +=  Transpose[Ma]. Estiff.getUStrain0[e,xxG]*dV -  Transpose[Ma]. getUStress0[e,xxG]*dV ;
    stress +=  Estiff. ( (BB.uuef) - getUStrain0[e,xxG] ) *dV  +   getUStress0[e,xxG]*dV ;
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
    Do[ R[[a]] += dV*(Transpose[B[[a]]].Estiff.getUStrain0[e,xxG]) - dV*(Transpose[B[[a]]].getUStress0[e,xxG]) +  dV*Na[[a]]*bodyforce, {a,nnode}  ]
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
    Do[ R[[a]] += dV*(Transpose[B[[a]]].Estiff.getUStrain0[e,xxG]) - dV*(Transpose[B[[a]]].getUStress0[e,xxG]) +  dV*Na[[a]]*bodyforce, {a,nnode}  ]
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



getStiffP[e_,nodeDofsList_,xxe_,{maxG_,  maxGredu_, maxGRHS_}]:=Module[{nnode,NaALL, dNadxALL, dNadyALL, dVAll,EstiffWS,B,allKK,iG,Na, dNadx, dNady, dV,allR,a,b },
   nnode = Length[xxe];
   B = Array[0 &, {nnode,2}];
   allKK = Table[Table[0,{k,1,nodeDofsList[[a]]},{l,1,nodeDofsList[[b]]}] , {a,1,nnode},{b,1, nnode}];
   allR  = Table[Table[0,{k,1,nodeDofsList[[a]]}] , {a,1,nnode}];
   EstiffWS=  getUSeepageTensor[e,  (Plus @@ xxe)/nnode  ];  (* evaluate Seepage properties at gravity centre of the element *) ;
  {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];
  For[ iG=1, iG<= maxG*maxG, iG++, {Na, dNadx, dNady, dV} =  {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
     Do[ B[[a]] = {dNadx[[a]], dNady[[a]] } , {a,nnode}];
     Do[  allKK[[ a, b]] +=   dV * B[[a]] .EstiffWS. B[[b]], {a, nnode},{b,nnode}];
  ];
{allKK//flattenBlockMatrix,allR//Flatten}];



(*calculation and graphic presentation of stresses and strains in SRI- and RI-element*)
postProcessCPE[e_,  uue_ , xxe_, {maxG_,  maxGredu_, maxGRHS_}] :=
  Module[{nnode, xxG, Estiff, a, b, NaALL, dNadxALL, dNadyALL, dVAll,
          aux, Na, dNadx, dNady, dV, B, iG,   epsilon, stress, uuG,  eps0 ,outEl },
   nnode = Length[xxe];
   B = Array[0 &, nnode, 3, 2];
   Estiff = getUElasticPlaneStrainStiffness[ e,  (Plus @@ xxe)/nnode ] ;
   {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxG];
    outEl = {};
   For[iG = 1, iG <= maxG*maxG, iG++,
     {Na, dNadx, dNady, dV} = {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
      xxG =  Na. xxe ;    uuG =  Na. uue ;
    Do[ B[[a]] = {  {dNadx[[a]], 0}, {0, dNady[[a]]}, { dNady[[a]],  dNadx[[a]]  }  }  ,{a,nnode}];  (* a *)
    epsilon =  Sum[B[[a]].uue[[a]], {a, 1, nnode  }  ];
    stress =  Estiff.(epsilon - getUStrain0[e,xxG] ) +  getUStress0[e,xxG];
      AppendTo[  outEl, ({xxG, uuG, epsilon , stress} // Flatten )  ];
     ]; (*iG*)
       outEl
   ];





(*calculation and graphic presentation of pore pressure and water velocities in CPE*P-element*)
postProcessCPEP[e_,  ppe_ ,scalingF_, xxe_, {maxG_,  maxGredu_, maxGRHS_}] :=
  Module[{nnode, xxG,ppG, EstiffWS, a, b, NaALL, dNadxALL, dNadyALL, dVAll,aux, Na, dNadx, dNady, dV, B, iG, vw ,outEl},
   nnode = Length[xxe];
   B = Array[0 &, {nnode,2}];
   EstiffWS=  getUSeepageTensor[e,  (Plus @@ xxe)/nnode  ];  (* evaluate Seepage properties at gravity centre of the element *) ;
  {NaALL, dNadxALL, dNadyALL, dVAll} = getCartD[xxe, maxGredu];
  outEl = {};
   For[iG = 1, iG <= maxGredu*maxGredu, iG++,
     {Na, dNadx, dNady, dV} = {NaALL, dNadxALL, dNadyALL, dVAll}[[All,iG]];
      xxG =  Na. xxe ;   ppG =  Na. ppe ;
     Do[ B[[a]] = {dNadx[[a]], dNady[[a]] } , {a,nnode}];  (* a *)
     vw=-EstiffWS.(Sum[B[[a]]*ppe[[a]], {a, 1, nnode  }  ]);
     AppendTo[  outEl, ({xxG , vw } // Flatten )  ];
   ]; (*iG*)
      outEl
   ];  (* water veloity will be calculated only with in maxGredu Gauss points (*set maxGredu to 1*) *)


Options[getCPE3Mesh]  = {edgeNodeList -> False};
getCPE3Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_}, splitMethod_:1, OptionsPattern[] ]:=Module[
     {blockSize, elements4,xis,xx,elements,l1x, l1y,splitMethodl=0},
     blockSize = Length[xxBlock];
     If[blockSize != 4  &&   blockSize != 8    ,  Print["only 4-nodal or 8-nodal Blocks are implemented"]; Abort[]];
     elements4=Flatten[Table[{irow*(ndivX+1)+icol+1,irow*(ndivX+1)+icol+2,(irow+1)*(ndivX+1)+icol+2,(irow+1)*(ndivX+1)+icol+1},{irow,0,ndivY-1},{icol,0,ndivX-1}],1];
     (*xis=Flatten[N[Table[{-1+2*i/ndivX,-1+2*j/ndivY},{j,0,ndivY},{i,0,ndivX}]],1];     old version -> without qdivX and qdivY*)
     If[qdivX == 1 && qdivY == 1, xis =   Flatten[N[  Table[{-1+2*i/ndivX, -1+2*j/ndivY}, {j, 0, ndivY}, {i, 0,  ndivX}]], 1];];
     If[qdivX == 1 && qdivY != 1, l1y = 2*(1 - qdivY)/(1 - qdivY^ndivY); xis = Flatten[  N[Table[{-1+2*i/ndivX, -1+  l1y*(1 - qdivY^j)/(1 - qdivY)}, {j, 0, ndivY}, {i, 0,    ndivX}]], 1];];
     If[qdivX != 1 && qdivY == 1, l1x = 2*(1 - qdivX)/(1 - qdivX^ndivX); xis = Flatten[ N[Table[{-1+l1x*(1 - qdivX^i)/(1 - qdivX), -1+  2*j/ndivY}, {j, 0, ndivY}, {i, 0, ndivX}]], 1];];
     If[qdivX != 1 && qdivY != 1, l1x = 2*(1 - qdivX)/(1 - qdivX^ndivX);  l1y = 2*(1 - qdivY)/(1 - qdivY^ndivY); xis =  Flatten[N[  Table[{-1+l1x*(1 - qdivX^i)/(1 - qdivX), -1+  l1y*(1 - qdivY^j)/(1 - qdivY)}, {j, 0, ndivY}, {i, 0,    ndivX}]], 1];];
     slash[{a_,b_,c_,d_}]:={{a,b,c},{c,d,a}};
     If[splitMethod!=1 && splitMethod!=2 &&  splitMethod!=3, Print["Warning: splitMethod =", splitMethod, " does not exist. Further splitMethod-parameter will be set to 1. Check getCPE3Mesh."]; splitMethodl=1 ];
     If[splitMethod==1||splitMethodl==1,elements=Flatten[Map[slash,elements4],1]];
     backslash[{a_,b_,c_,d_}]:={{a,b,d},{d,b,c}};
     If[splitMethod==2,elements=Flatten[Map[backslash,elements4],1]];
     crossX[e4_]:=Module[{m,xim,a,b,c,d}, {a,b,c,d}=e4; m=Length[xis]+1;
             xim=(xis[[a]]+xis[[b]]+xis[[c]]+xis[[d]])/4; xis=Append[xis,xim];
     {{a,b,m},{b,c,m},{c,d,m},{d,a,m}}];
    If[splitMethod==3,    elements=Flatten[(crossX[#]&/@elements4),1]];
    If[ blockSize == 4,   xx = Map[Sum[getNshape4[i, #] *xxBlock[[i]], {i, 1, 4}] &, xis] ];
    If[ blockSize == 8,   xx = Map[Sum[getNshape8[i, #] *xxBlock[[i]], {i, 1, 8}] &, xis] ];
   If[OptionValue[edgeNodeList],
    edgeNodes={Flatten[Table[icol+1, {icol, 0, ndivX}],1],
               Flatten[Table[(irow+1)*(ndivX+1), {irow, 0, ndivY}],1],
               Flatten[Table[ndivY*(ndivX+1)+icol+1, {icol, 0, ndivX}],1],
               Flatten[Table[irow*(ndivX+1)+1, {irow, 0, ndivY}],1]};
   Print["edgeNodes for simple mesh are:   \n ",edgeNodes[[1]], "\n" ,edgeNodes[[2]], "\n" ,edgeNodes[[3]], "\n" , edgeNodes[[4]] ];
   ];
{elements,xx,{}} ];

Options[getCPE4Mesh]  = {edgeNodeList -> False};
getCPE4Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_}, OptionsPattern[] ] :=  Module[ {xis, xx, elements, blockSize, l1x, l1y,edgeNodes},
   blockSize = Length[xxBlock];
   If[blockSize != 4  &&   blockSize != 8    ,  Print["only 4-nodal or 8-nodal Blocks are implemented"]; Abort[]];
   elements =  Flatten[Table[{irow*(ndivX+1)+icol+1,  irow*(ndivX+1)+icol+2, (irow+1)*(ndivX+1)+icol+2, (irow+1)*(ndivX+1)+icol+1},{irow, 0,ndivY- 1}, {icol, 0, ndivX-1}], 1];
   If[qdivX == 1 && qdivY == 1, xis =   Flatten[N[  Table[{-1+2*i/ndivX, -1+2*j/ndivY}, {j, 0, ndivY}, {i, 0,  ndivX}]], 1];];
   If[qdivX == 1 && qdivY != 1, l1y = 2*(1 - qdivY)/(1 - qdivY^ndivY);
       xis = Flatten[  N[Table[{-1+2*i/ndivX, -1+  l1y*(1 - qdivY^j)/(1 - qdivY)}, {j, 0, ndivY}, {i, 0,    ndivX}]], 1];];
   If[qdivX != 1 && qdivY == 1, l1x = 2*(1 - qdivX)/(1 - qdivX^ndivX);
       xis = Flatten[ N[Table[{-1+l1x*(1 - qdivX^i)/(1 - qdivX), -1+  2*j/ndivY}, {j, 0, ndivY}, {i, 0, ndivX}]], 1];];
   If[qdivX != 1 && qdivY != 1, l1x = 2*(1 - qdivX)/(1 - qdivX^ndivX);  l1y = 2*(1 - qdivY)/(1 - qdivY^ndivY);
       xis =  Flatten[N[  Table[{-1+l1x*(1 - qdivX^i)/(1 - qdivX), -1+  l1y*(1 - qdivY^j)/(1 - qdivY)}, {j, 0, ndivY}, {i, 0,    ndivX}]], 1];];
   If[ blockSize == 4,   xx = Map[Sum[getNshape4[i, #] *xxBlock[[i]], {i, 1, 4}] &, xis] ];
   If[ blockSize == 8,   xx = Map[Sum[getNshape8[i, #] *xxBlock[[i]], {i, 1, 8}] &, xis] ];
   If[OptionValue[edgeNodeList],
   edgeNodes={Flatten[Table[icol+1, {icol, 0, ndivX}],1],
               Flatten[Table[(irow+1)*(ndivX+1), {irow, 0, ndivY}],1],
               Flatten[Table[ndivY*(ndivX+1)+icol+1, {icol, 0, ndivX}],1],
               Flatten[Table[irow*(ndivX+1)+1, {irow, 0, ndivY}],1]};
   Print["edgeNodes for simple mesh are:   \n ",edgeNodes[[1]], "\n" ,edgeNodes[[2]], "\n" ,edgeNodes[[3]], "\n" , edgeNodes[[4]] ];
   ];
{elements, xx, {}} ];

Options[getCPE8Mesh]  = {edgeNodeList -> False};
getCPE8Mesh[xxBlock_,{ndivX_, qdivX_}, {ndivY_, qdivY_},  OptionsPattern[] ]:=Module[
   {xis,xx,elements4,elements8=Array[Array[0&,8]&,ndivX ndivY],lastCorner,lastmidSideHoriz,xisCorner,sides,
   xismidSideHoriz={},xismidSideVert={},e,col,row,i,j,blockSize,midSideHoriz,midSideVert,l1y,l1x,edgeNodes},
    blockSize = Length[xxBlock];
    If[blockSize !=4 && blockSize !=8 ,Print["only quadrilateral 4- or 8-nodal Blocks are implemented"];Abort[]];
     elements4=Flatten[Table[{(row-1) (ndivX+1)+col,(row-1) (ndivX+1)+col+1,row (ndivX+1)+col+1,row (ndivX+1)+col},{row,1,ndivY},{col,1,ndivX}],1];
     lastCorner=(ndivX+1) (ndivY+1);
    midSideHoriz=lastCorner+Table[i+ndivX j,{j,0,ndivY},{i,1,ndivX}]  ; (* table of hor. side node numbers increased by lastCorner *)
     lastmidSideHoriz=lastCorner+ndivX (ndivY+1);
     midSideVert=lastmidSideHoriz+Table[ i+(ndivX+1) j,{j,0,ndivY-1},{i,1,ndivX+1}  ]; (* table of vert. side node numbers increased by lastCorner *)
   If[qdivX == 1 && qdivY == 1, xisCorner =   Flatten[N[  Table[{-1+2*i/ndivX, -1+2*j/ndivY}, {j, 0, ndivY}, {i, 0,  ndivX}]], 1];
   ];
   If[qdivX == 1 && qdivY != 1, l1y = 2*(1 - qdivY)/(1 - qdivY^ndivY);
         xisCorner = Flatten[  N[Table[{-1+2*i/ndivX, -1+  l1y*(1 - qdivY^j)/(1 - qdivY)}, {j, 0, ndivY}, {i, 0, ndivX}]], 1];
   ];
   If[qdivX != 1 && qdivY == 1, l1x = 2*(1 - qdivX)/(1 - qdivX^ndivX);
         xisCorner = Flatten[ N[Table[{-1+l1x*(1 - qdivX^i)/(1 - qdivX), -1+  2*j/ndivY}, {j, 0, ndivY}, {i, 0, ndivX}]], 1];
   ];
   If[qdivX != 1 && qdivY   !=  1, l1x = 2*(1 - qdivX)/(1 - qdivX^ndivX);  l1y = 2*(1 - qdivY)/(1 - qdivY^ndivY);
          xisCorner =  Flatten[N[Table[{-1+l1x*(1- qdivX^i)/(1- qdivX), -1+ l1y*(1- qdivY^j)/(1- qdivY)}, {j, 0, ndivY}, {i, 0,ndivX}]], 1];
   ];
    sides = Partition[xisCorner,ndivX+1];
    Do[ AppendTo[ xismidSideHoriz , (Drop[ sides[[i]] ,1]+ Drop[ sides[[i]] ,-1])/2 ], {i,ndivY+1} ]; xismidSideHoriz = Flatten[ xismidSideHoriz ,1] ;
     sides = sides //Transpose;
     Do[ AppendTo[ xismidSideVert , (Drop[ sides[[i]] ,1]+ Drop[ sides[[i]] ,-1])/2 ], {i,ndivX+1} ]; xismidSideVert = Flatten[Transpose[ xismidSideVert] ,1] ;

    xis=Flatten[{xisCorner,xismidSideHoriz,xismidSideVert},1];elements8=Array[Array[0&,8]&,ndivX ndivY];
   Do[ e=(row-1) ndivX+col;
       elements8[[e]]=Flatten[{elements4[[e]],midSideHoriz[[row,col]],midSideVert[[row,col+1]],midSideHoriz[[row+1,col]],midSideVert[[row,col]]}],
   {row,1,ndivY}, {col,1,ndivX}];
   If[ blockSize == 4,  xx = Map[Sum[getNshape4[i, #] *xxBlock[[i]], {i, 1, 4}] &, xis] ];
   If[ blockSize == 8,  xx = Map[Sum[getNshape8[i, #] *xxBlock[[i]], {i, 1, 8}] &, xis] ];
   If[OptionValue[edgeNodeList],
   edgeNodes={Flatten[Append[Table[icol+1, {icol, 0, ndivX}],lastCorner+Table[i,{i,1,ndivX}] ],1],
              Flatten[Append[Table[(irow+1)*(ndivX+1), {irow, 0, ndivY}],lastmidSideHoriz+Table[ ndivX+1+(ndivX+1) j,{j,0,ndivY-1} ]],1],
              Flatten[Append[Table[ndivY*(ndivX+1)+icol+1, {icol, 0, ndivX}],lastCorner+Table[i+ndivX *ndivY,{i,1,ndivX}] ],1],
              Flatten[Append[Table[irow*(ndivX+1)+1, {irow, 0, ndivY}],lastmidSideHoriz+Table[1+(ndivX+1) j,{j,0,ndivY-1} ] ],1]};
    Print["edgeNodes for simple mesh are:   \n ",edgeNodes[[1]], "\n" ,edgeNodes[[2]], "\n" ,edgeNodes[[3]], "\n" , edgeNodes[[4]] ];
    ];
{elements8,xx,{}}
];


Options[getCPE6Mesh]  = {edgeNodeList -> False};
getCPE6Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_},   splitMethod_:1,  OptionsPattern[] ]:=Module[
{elements,elements9,xx,redu},
{elements9,xx,redu} = getCPE9Mesh[xxBlock,{ndivX, qdivX}, {ndivY, qdivY} ];
 slash[{a1_,a2_,a3_,a4_,a5_, a6_,a7_,a8_,a9_}]:={{a1,a2,a3,a5,a6,a9},{a1,a3,a4,a9,a7,a8}};
 backslash[{a1_,a2_,a3_,a4_,a5_, a6_,a7_,a8_,a9_}]:={{a1,a2,a4,a5,a9,a8},{a2,a3,a4,a6,a7,a9}};
 If[splitMethod==1,elements=Flatten[Map[     slash,elements9],1]];
 If[splitMethod==2,elements=Flatten[Map[backslash,elements9],1]];
{elements,xx,redu}
];


Options[getCPE9Mesh]  = {edgeNodeList -> False};
getCPE9Mesh[xxBlock_,{ndivX_, qdivX_}, {ndivY_, qdivY_},   OptionsPattern[] ]:=Module[
   {xis,xx,elements4,elements9=Array[Array[0&,9]&,ndivX ndivY],lastCorner,lastmidSideHoriz,xisCorner,
   xismidSideHoriz={},xismidSideVert={},xisMiddle={},e,col,row,i,j,blockSize,midSideHoriz,midSideVert,l1y,l1x,lastmidSideVert,middles,edgeNodes},
   blockSize = Length[xxBlock] ;
    If[blockSize !=4 && blockSize !=8 ,Print["only quadrilateral 4- or 8-nodal Blocks are implemented"];Abort[]];
    elements4=Flatten[Table[{(row-1) (ndivX+1)+col,(row-1) (ndivX+1)+col+1,row (ndivX+1)+col+1,row (ndivX+1)+col},{row,1,ndivY},{col,1,ndivX}],1];
     lastCorner=(ndivX+1)*(ndivY+1);
     midSideHoriz=lastCorner+ Table[i+ndivX*j ,{j,0,ndivY},{i,1,ndivX}];
     lastmidSideHoriz=lastCorner+ndivX (ndivY+1);
     midSideVert=lastmidSideHoriz+Table[ i+(ndivX+1)*j,{j,0,ndivY-1},{i,1,ndivX+1}  ];
     lastmidSideVert=lastmidSideHoriz+(ndivX+1)* ndivY;
     middles = lastmidSideVert + Table[ i + ndivX*j,{j,0,ndivY-1},{i,1,ndivX} ] ;

  If[qdivX == 1 && qdivY == 1, xisCorner =   Flatten[N[  Table[{-1+2*i/ndivX, -1+2*j/ndivY}, {j, 0, ndivY}, {i, 0,  ndivX}]], 1];
    ];
   If[qdivX == 1 && qdivY != 1, l1y = 2*(1 - qdivY)/(1 - qdivY^ndivY);
         xisCorner = Flatten[  N[Table[{-1+2*i/ndivX, -1+  l1y*(1 - qdivY^j)/(1 - qdivY)}, {j, 0, ndivY}, {i, 0, ndivX}]], 1];
    ];
   If[qdivX != 1 && qdivY == 0, l1x = 2*(1 - qdivX)/(1 - qdivX^ndivX);
         xisCorner = Flatten[ N[Table[{-1+l1x*(1 - qdivX^i)/(1 - qdivX), -1+  2*j/ndivY}, {j, 0, ndivY}, {i, 0, ndivX}]], 1];
    ];
   If[qdivX != 1 && qdivY   !=  1, l1x = 2*(1 - qdivX)/(1 - qdivX^ndivX);  l1y = 2*(1 - qdivY)/(1 - qdivY^ndivY);
          xisCorner =  Flatten[N[Table[{-1+l1x*(1- qdivX^i)/(1- qdivX), -1+ l1y*(1- qdivY^j)/(1- qdivY)}, {j, 0, ndivY}, {i, 0,ndivX}]], 1];
    ];

     sides = Partition[xisCorner,ndivX+1];
     Do[ AppendTo[ xismidSideHoriz , (Drop[ sides[[i]] ,1]+ Drop[ sides[[i]] ,-1])/2 ], {i,ndivY+1} ]; xismidSideHoriz = Flatten[ xismidSideHoriz ,1] ;
     sides = sides //Transpose;
     Do[ AppendTo[ xismidSideVert , (Drop[ sides[[i]] ,1]+ Drop[ sides[[i]] ,-1])/2 ], {i,ndivX+1} ]; xismidSideVert = Flatten[Transpose[ xismidSideVert] ,1] ;
      sides = Partition[ xismidSideVert, ndivX+1]  ;
     Do[ AppendTo[ xisMiddle , (Drop[ sides[[i]] ,1]+ Drop[ sides[[i]] ,-1])/2 ], {i,ndivY} ]; xisMiddle = Flatten[ xisMiddle ,1] ;
     xis=Flatten[{xisCorner,xismidSideHoriz,xismidSideVert,xisMiddle},1];

     elements9=Array[Array[0&,9]&,ndivX ndivY];
    Do[ e=(row-1) ndivX+col;
     elements9[[e]]=Flatten[{elements4[[e]],midSideHoriz[[row,col]],midSideVert[[row,col+1]],midSideHoriz[[row+1,col]],midSideVert[[row,col]],middles[[row,col]]  }],
      {row,1,ndivY}, {col,1,ndivX}];
   If[ blockSize == 4,  xx = Map[Sum[getNshape4[i, #] *xxBlock[[i]], {i, 1, 4}] &, xis] ];
   If[ blockSize == 8,  xx = Map[Sum[getNshape8[i, #] *xxBlock[[i]], {i, 1, 8}] &, xis] ];
   If[OptionValue[edgeNodeList],
   edgeNodes={Flatten[Append[Table[icol+1, {icol, 0, ndivX}],lastCorner+Table[i,{i,1,ndivX}] ],1],
              Flatten[Append[Table[(irow+1)*(ndivX+1), {irow, 0, ndivY}],lastmidSideHoriz+Table[ ndivX+1+(ndivX+1) j,{j,0,ndivY-1} ]],1],
              Flatten[Append[Table[ndivY*(ndivX+1)+icol+1, {icol, 0, ndivX}],lastCorner+Table[i+ndivX *ndivY,{i,1,ndivX}] ],1],
              Flatten[Append[Table[irow*(ndivX+1)+1, {irow, 0, ndivY}],lastmidSideHoriz+Table[1+(ndivX+1) j,{j,0,ndivY-1} ] ],1]};
    Print["edgeNodes for simple mesh are:   \n ",edgeNodes[[1]], "\n" ,edgeNodes[[2]], "\n" ,edgeNodes[[3]], "\n" , edgeNodes[[4]] ];
   ];
{elements9,xx,{}}
];


(*Append meshes*)
AppendMeshes[mesh1_, mesh2_] :=  Module[{ele1, ele2, ele3, ele, xx1, xx2, xx, n1, red1, red2, red},
  ele1 = mesh1[[1]]; xx1 = mesh1[[2]]; red1 = mesh1[[3]];
  ele2 = mesh2[[1]]; xx2 = mesh2[[2]]; red2 = mesh2[[3]];
  xx = Join[xx1, xx2]; n1 = Length[xx1]; ele3 = (#1 + n1 &) /@ ele2;
  Null; red2 = (#1 + n1 &) /@ red2; Null; red = Join[red1, red2];
  ele = Join[ele1, ele3]; {ele, xx, red}]

(*Renumbering nodes on element-lists under conditions   turbo    *)
RenumberMultipleCoincidingNodes[mesh_ ] :=  Module[{xx, ele, red, n, dx, a, b},
  {ele, xx, red} = mesh; n = Length[xx];
  Do[ If[ Not[ whereUGlueCoincidigNodes[ a,  xx[[a]]  ]], Continue[]  ] ;
      Do[  dx = xx[[a]]- xx[[b]]; If[dx.dx < 0.0001, AppendTo[red, b]; (ele = ele /. b -> a)], {b, a+1, n} ]
  ,{a,1,n-1}];
  {ele, xx, red}];

Options[showMesh]  = { nodeLabels -> False, elementLabels -> False};
showMesh[ {elements_, xx_ , redu_}, OptionsPattern[] ] :=
  Module[{z={}, elNames={}, zz, lines, nodeNames ={},  a, nelem, nnode, enods, nL, eL},
   nelem  = Length[elements];
   Do[
   enods =  elements[[e]];
	 enods = Select[enods, #!=0& ];
   nnode = Length[enods];
   If[nnode == 3 , AppendTo[z,  xx[[ enods[[#]] ]] & /@ {1,2,3,1} ]         ];
   If[nnode == 4 , AppendTo[z,  xx[[ enods[[#]] ]] & /@ {1,2,3,4,1} ]         ];
   If[nnode == 6 , AppendTo[z,  xx[[ enods[[#]] ]] & /@ {1,4,2,5,3,6,1} ]         ];
   If[nnode >=  8 , AppendTo[z, xx[[  enods[[#]] ]] & /@ {1,5,2,6,3,7,4,8,1} ] ];
   If[ OptionValue[elementLabels] , AppendTo[elNames, Text[e, Sum[xx[[ enods[[a]]   ]], {a,1,nnode}] /nnode  ] ] ];
   ,{e,nelem}];
   lines = Map[Line, z];
   If[    OptionValue[nodeLabels] , nodeNames = Table[Text[a, xx[[a]]], {a, 1, Length[xx]}]     ];
    nodeNames = Select[nodeNames,Not[MemberQ[redu,#[[1]]]]&];
   Show[Graphics[{Darker[White], lines, Black,  nodeNames , Red,  elNames}],  TextStyle -> {FontSize -> 14}, AspectRatio -> Automatic]
];




assignElementType[mesh_] :=  Module[{ListOfElementTypes,type, xxGC, elements, xx, reduNodes, possibleTypes ,nel,xxe,nnode,e},
 possibleTypes = {"CPE4R","CPE3SRI","CPE4SRI","CPE8SRI","CPE9SRI","CPE4EAS","CPE4HE","CPE4P","CPE8P","Cu8p4w9"} ;
{elements, xx,reduNodes} = mesh;   nel = Length[elements];
ListOfElementTypes = Array[ 0&, nel];
   Do[ xxe = xx[[#]] & /@ elements[[e]]; nnode= Length[xxe]; xxGC=(Plus @@ xxe)/nnode;
       type=getUElementType[ xxGC ,e ];
       If[ Not[MemberQ[possibleTypes, type]],  Print[ "Error in assignElementType: unknown  user type ", type ," assigned to element e =",e   ]; Abort[]; ]  ;
       ListOfElementTypes[[e]] = type ;
    ,{e,1,nel}
];
ListOfElementTypes
];






getDOFsList[ ElementType_]:=Module[{nodeLocalDofsList,nodeDofs},
   If[MemberQ[ {"CPE4R","CPE4SRI","CPE4EAS","CPE4HE"},ElementType], nodeLocalDofsList={{2,2,2,2},{{1,2},{1,2},{1,2},{1,2}},{1,3,5,7}}];
   If[MemberQ[ {"CPE8R","CPE8SRI"},ElementType],nodeLocalDofsList={{2,2,2,2,2,2,2,2},{{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2}},{1,3,5,7,9,11,13,15}}];
   If[MemberQ[ {"CPE9R","CPE9SRI"},ElementType],nodeLocalDofsList={{2,2,2,2,2,2,2,2,2},{{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2},{1,2}},{1,3,5,7,9,11,13,15,17}}];
   If[MemberQ[ {"CPE3R","CPE3SRI"},ElementType],nodeLocalDofsList={{2,2,2},{{1,2},{1,2},{1,2}},{1,3,5}}];
   If[ElementType == "CPE4P" , nodeLocalDofsList={{1,1,1,1},{{8},{8},{8},{8}},{1,2,3,4}}];
   If[ElementType == "CPE8P" , nodeLocalDofsList={{1,1,1,1,1,1,1,1},{{8},{8},{8},{8},{8},{8},{8},{8}},{1,2,3,4,5,6,7,8}}];
   If[ElementType == "Cu8p4w9", nodeLocalDofsList={{5,5,5,5,4,4,4,4,2},{{1,2,8,12,13},{1,2,8,12,13},{1,2,8,12,13},{1,2,8,12,13},{1,2,12,13},{1,2,12,13},{1,2,12,13},{1,2,12,13},{12,13}},{1,6,11,16,21,25,29,33,37}}];
nodeLocalDofsList];

getUGaussInt[ ElementType_]:=Module[ {GaussInt},
   If[MemberQ[ {"CPE4R","CPE4SRI","CPE4EAS","CPE4HE"}, ElementType], GaussInt = {2,1,3}];
   If[MemberQ[ {"CPE8R","CPE8SRI"}, ElementType], GaussInt = {3,1,3} ];
   If[MemberQ[ {"CPE9R","CPE9SRI"}, ElementType],  GaussInt = {3,1,3} ];
   If[MemberQ[ {"CPE3R","CPE3SRI"}, ElementType],  GaussInt = {2,1,2} ];
   If[ElementType == "CPE4P" ,  GaussInt = {2,1,2} ];
   If[ElementType == "CPE8P" ,   GaussInt = {2,1,3} ];
   If[ElementType == "Cu8p4w9",  GaussInt = {3,1,3}  ];
 GaussInt ];



DimensionsGlobOrig[mesh_,ListOfElementTypes_] :=  Module[{elements, xx, reduNodes,nnods, iList,elemsAta,typeList,nodeGlobalDofsList,nDim,typeDOFs,
                                                            nodeLocalDofsList,nel,a,b, aux,nelemAta, ae, dofs, globalPosition},
      {elements, xx, reduNodes} = mesh;               nnods = Length[xx];
      nel=Length[elements];                           nodeLocalDofsList=Array[0&,nel];
      typeDOFs=Array[0&,nel];                         nodeGlobalDofsList=Array[0&,nnods];

Do[ (*  generates full DOFdescription = nodeLocalDofsList and  extracts   DOFlabels = typeDOFs  for each element e  *)
    nodeLocalDofsList[[e]]=getDOFsList[ ListOfElementTypes[[e]] ];   (* get typeDOFs = list2 = list of nnode nodal DOF-Labels *)
    typeDOFs[[e]]=nodeLocalDofsList[[e,2]];        (* typeDOFs[[e]] = List of list of DOF-labels in nodes of  the element e, e.g. {{1,2},{1,2},{1,2},{1,2}} for CPE4SRI *)
    If[Length[ typeDOFs[[e]] ]  != Length[elements[[e]]], Print["number of nodes in element ",e, " different than required by " , ListOfElementTypes[[e]]   ]; Abort[]; ];
  ,{e,nel} ];

  For[a=1,a<=nnods,a++,                                            (* large loop for each global node a *)
    typeList ={};                                                   (* container  for all DOF-labels  at  a from docking elements  *)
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


canonicalFormOfMPCEquations[mesh_, nodeGlobalDofsList_]:= Module[{allMPCEquations, xx,nnode, allEqNodes , Dirichlet,value,
                                                                  a,i,npinU,npinF,aU,bU,aF,bF,listU,listF,pinU,pinF},
xx=mesh[[2]]; nnode=Length[xx];
allMPCEquations=listOfMPCEquations;
allEqNodes =  allMPCEquations[[All,All,2]]  //Flatten ;    (* DeleteDuplicates ? *)
If[ Max[allEqNodes] > nnode ||  Min[allEqNodes] < 0,     (* if node == 0 then k counts as RHS *)
   Print[ "Error in canonicalFormOfMPCEquations: listOfMPCEquations contains nodes ", allEqNodes ," outside (0 - ", nnode," ) range"]; Abort[];];
 (* loop over all nodes and their DOFs for DirichletBC *)
    Do[ {Dirichlet,value} = getUDirichletBC[xx[[a]], a, i]  ;
        If[ Dirichlet,  AppendTo[allMPCEquations,{{1,a,i},{value,0,0}}]  ] ;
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
]


imposeDirichletAlgebraically[mesh_,KKorig_,RRorig_,unknownsGlobOrig_,{nDim_,nodeGlobalDofsList_},allMPCEquations_]:=
      Module[{xx,nnode,nEq, DOFglob,Kglob,Rglob,unknowns, kMatrix,k0Matrix,equation,ndof,c,a,i, hereDOFs, offset,  idof,eq,d,b,j,k,l,gammax},

Print["IMPOSING BOUNDARY CONDITIONS - imposeDirichletAlgebraically"];

xx=mesh[[2]];nnode=Length[xx];
nEq  = Length[allMPCEquations ];DOFglob=nDim+nEq;

Kglob= Array[0 &, {DOFglob, DOFglob}];
Rglob= Array[ 0 &,DOFglob];

kMatrix= Array[0 &, {nDim, nEq}]; k0Matrix= Array[0 &,nEq];

Do[ equation=allMPCEquations[[eq]]; ndof=Length[equation];

   Do[{c,a,i}=equation[[idof]];
       {hereDOFs, offset}= nodeGlobalDofsList[[a]] ;
       If[!MemberQ[ hereDOFs , i],  Print["Error in imposeDirichletAlgebraically:  DOF= ",i, "absen in node ",a, ".  It has only " , hereDOFs  ]; Abort[];];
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
Print["     Completed..."];
{Kglob, Rglob, unknowns}];


(* statics, each node has 1 dofs *)
penalizeConstraints[mesh_,KKorig_,RRorig_,unknownsGlobOrig_,{nDim_,nodeGlobalDofsList_},allMPCEquations_, penalty_:10^10. ] := Module[ {Kglob, Rglob,unknowns,nEq,equation,ndof,c,a,i,d,b,j,idof,jdof},
Print["IMPOSING BOUNDARY CONDITIONS - penalizeConstraints"];
Kglob= KKorig; Rglob = RRorig; unknowns=unknownsGlobOrig;
(* handle BC  *)
(* handle equation-MPC of type  sum_ {n=1}^ndof(  k_ {n} . u_{n a i} ) - k_ {0} == 0 , free coefficient k_ 0 is obligatory and appears as {k_ 0,0,0}  in last element of equation *)
nEq  = Length[ allMPCEquations ];
Do[ equation = allMPCEquations[[ eq ]];  ndof = Length[ equation ];
    Do[ {c,a,i} = equation[[idof]]; {d,b,j} =equation[[jdof]];
        If[!MemberQ[nodeGlobalDofsList[[a,1]],i], Print[Style["Error in penalizeConstraints:  DOF= "  , 14, Red, Bold],Style[i  , 14, Red, Bold],
                                                  Style["  does not exist for chosen ElemetType. Check following input functions: listOfPinPairsU, listOfPinPairsF, listOfMPCEquations."  , 14, Red, Bold]]; Abort[];];
        Kglob[[ nodeGlobalDofsList[[a,2]]-1+Position[nodeGlobalDofsList[[a,1]], i ][[1,1]],  nodeGlobalDofsList[[b,2]]-1+Position[nodeGlobalDofsList[[b,1]], j ][[1,1]] ]] += c*d*penalty,  {idof ,1, ndof-1},{jdof ,1,ndof-1}];
    Do[ {c,a,i} = equation[[ndof]]; {d,b,j} =equation[[jdof]]; Rglob[[ nodeGlobalDofsList[[b,2]]-1+Position[nodeGlobalDofsList[[b,1]], j ][[1,1]] ]] += c*d*penalty,   {jdof ,1,ndof-1}];   (* a and i should be both 0 here *)
  ,{eq, nEq}];
Print["     Completed..."];
{Kglob, Rglob, unknowns}];


calculateGlobalMatrices[mesh_,  ListOfElementTypes_,{nDim_,nodeGlobalDofsList_}] :=  Module[{nEl, nnode, cond, Type, xxGC, elements, xx, reduNodes,  Cload, nel, nextDOFs, nCload, pos1,
          Rglob, Rglob2,RglobOrig, KglobOrig,  i,j, thisElType, xxe, KK, RR,   ListOfAllunknowns, unknownsGlob, e, nodeLocalDofsList,tt,a, ag,bg,posa1,posb1,plusak,plusbk,nDOFsIna,nDOFsInb,  thisDOFs ={0,0}, GaussInt},

{elements, xx, reduNodes} = mesh; nnode = Length[xx]; nel = Length[elements];

(*initialization of variables and matrices*)
   nodeLocalDofsList = Array[0 &, nel];
   KglobOrig = Array[0 &, {nDim,nDim}];
   RglobOrig = Array[0 &, nDim];
   Rglob2 = Array[0 &, nDim];
   Rglob = Array[0 &, nDim];
   Clear[ u1,u2,u3,\[Omega]12,\[Omega]23,\[Omega]13,T,P,z1,z2,z3,w1,w2,w3 ];
   ListOfAllunknowns={u1,u2,u3,\[Omega]12,\[Omega]23,\[Omega]13,T,P,z1,z2,z3,w1,w2,w3};

   unknownsGlob={};
    Do[ nextDOFs =  ListOfAllunknowns[[#]][a] &/@ nodeGlobalDofsList[[a,1]]   ;
        AppendTo[unknownsGlob, nextDOFs ]//Flatten;
      ,{a,1,nnode}];


   Do[  (* a loop over all global nodes to add concentrated loads to the correct position of the RHS = Rglob2   *)
        pos1=  nodeGlobalDofsList[[a,2]] ;      (* position of the first DOF of node a in the global vector of DOFs *)
         thisDOFs = nodeGlobalDofsList[[a,1]] ;   (* DOF-labels at node a *)
         Cload = getUCload[ a ];
         If[ Length[thisDOFs ] >= 2,      thisDOFs  =  thisDOFs[[1;;2]] ];       (* number of DOFS here *)
         If[ thisDOFs == {1,2}, Rglob2[[ pos1 ;; pos1+1 ]]  +=  Cload   ];        (* Cload contains usually two DOFs beginning with 1 *)
       ,{a,1,nnode}   ];

(* Global system*)
   Print["BUILDING GLOBAL STIFFNESS MATRIX AND GLOBAL RHS"];   Print[ProgressIndicator[Dynamic[e/nel]]];
   For[e = 1, e <= nel, e++,
			  xxe = xx[[#]] & /@ elements[[e]];
        thisElType = ListOfElementTypes[[e]];
			  GaussInt = getUGaussInt[ thisElType ];

         nodeLocalDofsList=getDOFsList[ thisElType ];
         If[MemberQ[{"CPE4SRI","CPE8SRI","CPE9SRI","CPE3SRI"} ,thisElType],    {KK, RR} = getStiffSRI[e, nodeLocalDofsList[[1]], xxe,   GaussInt ]];
         If[thisElType == "CPE4R",                                             {KK, RR} = getStiffR[e,nodeLocalDofsList[[1]],xxe,  GaussInt ]];
         If[thisElType == "CPE4EAS",                            							 {KK, RR} = getStiffEAS[e, nodeLocalDofsList[[1]], xxe,  GaussInt ]];
         If[thisElType == "CPE4HE",                             							 {KK, RR} = getStiffHE[e, xxe, GaussInt ]];
         If[thisElType == "CPE4P" || thisElType == "CPE8P",     							 {KK, RR} = getStiffP[e, nodeLocalDofsList[[1]], xxe, GaussInt ]];
         If[thisElType == "Cu8p4w9",   tt=Sum[nodeLocalDofsList[[1]][[i]],{i,1,Length[elements[[e]]]}]; KK=Array[1&,{tt,tt}]; RR=Array[1&,tt];];

       (*   Assemble RR   of  this element  *)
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
Print["  Completed..."];
RglobOrig += Rglob2;
{KglobOrig ,RglobOrig,unknownsGlob //Flatten }];


solveGlobalSystem[Kglob_,Rglob_,unknowns_] :=
  Module[{solu, e,GaussInt,nodeLocalDofsList,nodeGlobalDofsList,nDim,tt,
         unkString,U1unkn,U2unkn,U3unkn,\[Omega]12unkn,\[Omega]23unkn,\[Omega]13unkn,Tunkn,Punkn,W1unkn,W2unkn,W3unkn,Gunkn, U1Sol,U2Sol,U3Sol,
          Omega12Sol,Omega23Sol,Omega13Sol,TSol,PSol,W1Sol,W2Sol,W3Sol,GammaSol,
         UglobSol},
Print["SOLVING THE GLOBAL SYSTEM"];
solu =   Quiet[ Solve[Kglob.unknowns == Rglob, unknowns]][[1]] ;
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
If[Length[U1Sol]>0,Print["displacements are calculated  "]];
If[Length[Omega12Sol]>0,Print["rotations are calculated   " (*{Omega12Sol,Omega23Sol,Omega13Sol}//Transpose*)]];
If[Length[PSol]>0,Print["pore presures are calculated "]];
If[Length[W1Sol]>0,Print["water velocities are calculated  ", {W1Sol,W2Sol}//Transpose]];
{UglobSol,PSol,GammaSol}];


(*  to be called direktly from a notebook by user*)
postProcessU[mesh_, ListOfElementTypes_, Uglobsol_,  nodeGlobalDofsList_] := Module[
   {elements, xx, reduNodes,nel, i,j,  e, xxe,uPosition,uue, ppe, x, y, ux,uy, e11, e22, g12, ee, s11, s22, s12, ss,vw1,vw2, outEl, out, output,thisType,GaussInt},
  {elements, xx, reduNodes} = mesh;   nel= Length[elements];
  If[MemberQ[(MemberQ[{"CPE4R","CPE3SRI","CPE4SRI","CPE8SRI","CPE9SRI","CPE4EAS","CPE4HE"},#]&/@ ListOfElementTypes),False],
         Print["Error in postProcessU: I work for CPE4R/ CPE3SRI/ CPE4SRI/ CPE8SRI/ CPE9SRI/ CPE4EAS/ CPE4HE element types only" ]; Abort[]; ];
  uPosition=((nodeGlobalDofsList[[#]] & /@ elements)[[All,All,2]]+1)/2;

out = {};
For[e = 1, e <= nel, e++,
    thisType = ListOfElementTypes[[e]];
		GaussInt = getUGaussInt[ thisType ];
    xxe = xx[[#]] & /@ elements[[e]];
    If[thisType == "CPE4EAS",uue = Uglobsol[[#]] & /@ uPosition[[e]];  outEl= postProcessEAS[e, uue, xxe, GaussInt];   ];
    If[thisType == "CPE4HE", uue = Uglobsol[[#]] & /@ uPosition[[e]];  outEl= postProcessHE[e, uue, xxe,  GaussInt];  ];
    If[MemberQ[{"CPE4SRI" , "CPE4R" ,"CPE8SRI", "CPE9SRI", "CPE3SRI"} ,thisType], uue = Uglobsol[[#]] & /@ uPosition[[e]];  outEl = postProcessCPE[ e, uue, xxe, GaussInt];   ];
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


Options[postProcessP]  = {scalingFactor -> 1, nContours -> 40};
postProcessP[mesh_, ListOfElementTypes_, PGlobsol_,   nodeGlobalDofsList_,   OptionsPattern[] ] := Module[
 {elements, xx, reduNodes,nel, i,j, e, deformedxx, xxe,uPosition, pPosition,eaux,uue, ppe,xyp,g1,g2,vw1,vw2,data,vectorPlotList,countouPlotList,sF, out,outEl,nRedu,xxRedu,thisElType,GaussInt },
 {elements, xx, reduNodes} = mesh;
nel= Length[elements];
If[MemberQ[(MemberQ[{"CPE4P","CPE8P"},#]&/@ ListOfElementTypes),False], Print[ "Error:  postProcessP is avialable for CPE4P and CPE8P elements only" ]; Abort[];    ];
pPosition=((nodeGlobalDofsList[[#]] & /@ elements)[[All,All,2]]) ; deformedxx=xx; eaux=elements//Flatten//DeleteDuplicates//Sort;
out = {};
sF = OptionValue[scalingFactor] ;
out={};
For[e = 1, e <= nel, e++,
    xxe = xx[[#]] & /@ elements[[e]];
		thisElType = ListOfElementTypes[[e]];
    GaussInt = getUGaussInt[ thisElType ];
    ppe = PGlobsol[[#]] & /@pPosition[[e]];
    outEl= postProcessCPEP[e, ppe, sF, xxe, GaussInt];
		out = Join[out, outEl];
   ];
{x, y,vw1,vw2} = Transpose[out];
nRedu =    Length[reduNodes];   xxRedu = xx;
If[ nRedu > 0,  Do[ xxRedu = Drop[xxRedu, { reduNodes[[i]] } ]
                   ,  {i,nRedu,1,-1  }];	];
countouPlotList = {Transpose[xxRedu][[1]], Transpose[xxRedu][[2]], PGlobsol  } //Transpose;

g1=ListContourPlot[countouPlotList, AspectRatio  -> Automatic, Contours->OptionValue[nContours], ContourLabels ->True, PlotRange -> All, ColorFunction -> "Rainbow" ] ;
g2=Graphics[{Blue,PointSize[Medium],Point[Table[{x[[i]],y[[i]]},{i,1,Length[x]}]],Darker[Blue],
              Arrowheads[Medium],Table[Arrow[{{x[[i]],y[[i]]},{x[[i]]+sF*vw1[[i]],y[[i]]+sF*vw2[[i]]}}],{i,1,Length[x]}]}];
If[ sF > 0,  Print[Show[g1,g2] ],  Print[Show[g1]] ] ;
Print[" water velocity will be calculated only in 1 Gauss point (set maxGredu to 1), e.g. GaussInt = {2,1,2}  "];
{deformedxx, x,y, vw1,vw2}
];


(* plot  a single  element from a mesh. if you have just one elemement with given coordinates you must construct a miniMesh = { {{1,2,3,4,5,6}} , xxe, {}  } *)

Options[showElement] = {   nodeLabels -> True, elementLabels -> True, gaussPoints -> {{}}   };

showElement[mesh_, ie_,   OptionsPattern[] ] := Module[
  {elements, xx, xxe, xxC, nnode, nodes, nG, nDim, LLLs, path, xxpath, g1,g2, g3,shift, xxG, x, e, koniec, elNames, nodeNames, plotGauss,xiG},
  {elements, xx} = mesh[[1 ;; 2]]; nodes = elements[[ie]];
  nodes= Select[nodes,#!=0&];
   xxe = xx[[#]] & /@ nodes;  shift = 0.03*Norm[ xxe[[1]] - xxe[[2]]]*{1, 1};
   nnode = Length[nodes];
  Which[nnode == 3, path = {1, 2, 3, 1},
   nnode == 4, path = {1, 2, 3, 4, 1},
   nnode == 6, path = {1, 4, 2, 5, 3, 6, 1},
   nnode == 8, path = {1, 5, 2, 6, 3, 7, 4, 8, 1},
   nnode == 9, path = {1, 5, 2, 6, 3, 7, 4, 8, 1}
   ]; xxpath = xxe[[#]] & /@ path;
  g1 = Graphics[{Line[xxpath], PointSize[Large], Red, Point[xxpath]}];
  elNames = {}; nodeNames = {};
	 xiG =	OptionValue[gaussPoints] ;
	If[  Length[ Flatten[ xiG ]] > 0, plotGauss= True; {nG, nDim} = Dimensions[xiG];   If[nDim == 3, LLLs = xiG],    plotGauss=False ] ;
	If[ OptionValue[elementLabels] ,    elNames = { Text[ie, (Plus@@xxe)/nnode] }];
  If[ OptionValue[nodeLabels] ,    nodeNames =    Table[Text[ Style[ nodes[[a]], Red ], xxe[[a]] + shift  ], {a, 1, nnode}]
     ];
  g2 = Graphics[ nodeNames ~Join~ elNames ];
  g3=Graphics[]; If[!plotGauss, Goto[koniec]];
  xxG = {};
  Which[nnode == 3, xxC = xxe[[#]] & /@ {1, 2, 3};   Do[AppendTo[xxG, LLLs[[iG]].xxC], {iG, 1, nG}],
   nnode == 6,    xxC = xxe[[#]] & /@ {1, 2, 3};    Do[AppendTo[xxG, LLLs[[iG]].xxC], {iG, 1, nG}],
   nnode == 4, {x, e} = xiG;    Do[AppendTo[xxG, getNshape4dd[x, e][[1]].xxe], {iG, 1, nG}],
   nnode == 8, {x, e} = xiG;    Do[AppendTo[xxG, getNshape8dd[x, e][[1]].xxe], {iG, 1, nG}],
   nnode == 9, {x, e} = xiG;    Do[AppendTo[xxG, getNshape9dd[x, e][[1]].xxe], {iG, 1, nG}]];
   g3 = Graphics[{PointSize[Large], Blue, Point[xxG]  } ~Join~   Table[Text[Style[ iG, Blue ], xxG[[iG]] + shift  ], {iG, 1, nG}]   ];
  Label[koniec];
  Show[{g1, g2, g3}] ]


(* shows the movement corresponding to the given mode number *)
Options[showElementEigenmode] = {noRigid -> False};
showElementEigenmode[mesh_, ie_, Kel_, imode_, OptionsPattern[]] :=   Module[
   {elements, xx, xxe, nnode, xxe3, xxe3r, ux, uy, ur, ur3, Kel1,   eigV, eigV2, lines},
   { elements, xx} = mesh[[1 ;; 2]];
   xxe = xx[[#]] & /@ elements[[ie]];
   nnode = Length[xxe];
   If[ OptionValue[noRigid] ,
    xxe3 = Append[Transpose[xxe], Array[0 &, nnode]] // Transpose;
    ux = Flatten[Array[{1, 0} &, nnode]];
    uy = Flatten[Array[{0, 1} &, nnode]];
    xxe3r = (# - xxe3[[1]]) & /@ xxe3;
    ur3 = Cross[{0, 0, 1}, #] & /@ xxe3r;
    ur = Drop[Transpose[ur3], -1] // Transpose // Flatten;
    Kel1 =   Kel + 1000*Outer[Times, uy, uy] + 1000*Outer[Times, ux, ux] +  1000*Outer[Times, ur, ur]
    , Kel1 = Kel] ;
   eigV = Eigenvectors[Kel1][[imode]]; eigV2 = Partition[eigV, 2];
   lines = Line[{xxe[[#]], xxe[[#]] + eigV2[[#]]}] & /@ Range[nnode];
   Show[{showElement[mesh, ie], Graphics[lines]}]
   ];


(*  this module contourplots  the column  FieldNumber  over deformed GP and plot the deformed mesh  by user *)
Options[plotPostProcessU] = {xxuu -> {1,2,3,4}};
plotPostProcessU[mesh_,Uglobsol_,outputGl_,FieldNumber_, scalingFactor_: 1, OptionsPattern[] ] :=  Module[
{g1,g2,elements, xx, reduNodes,numberOfGraphics,i,deformedxx,deformedxxG,eaux,x,y,ux,uy,OutputField,meshDeformed},
  xxuuu = OptionValue[xxuu] ;
  x  = Transpose[outputGl][[  xxuuu[[1]] ]];
  y  = Transpose[outputGl][[  xxuuu[[2]] ]];
 ux  = Transpose[outputGl][[  xxuuu[[3]] ]];
 uy  = Transpose[outputGl][[  xxuuu[[4]] ]];

OutputField= Transpose[outputGl][[FieldNumber]];
{elements, xx, reduNodes} = mesh;

deformedxxG={x+scalingFactor*ux,y+scalingFactor*uy};     (* shifted *)

g1=ListContourPlot [Transpose[{deformedxxG[[1]],deformedxxG[[2]], OutputField }],
                     ContourLabels ->All, ColorFunction->"DarkRainbow", PlotRange -> All, AspectRatio->Automatic];

If[ Dimensions[xx] == Dimensions[Uglobsol],  deformedxx=xx+ Uglobsol,   deformedxx=xx; Print[" plotPostProcessU error: different Dimensions of Uglobsol and xx"]  ];

(*
eaux=elements//Flatten//DeleteDuplicates//Sort;
Do[deformedxx[[i]]+=scalingFactor*Uglobsol[[ Position[eaux,i][[1,1]] ]];,{i,eaux}];
 ***** check it ******
 *)

meshDeformed = {elements, deformedxx, reduNodes};
g2 = showMesh[ meshDeformed  ] ;
 Show[ g1,g2 ]
];

calculateUglobSolInNode[a_, mesh_, nodeGlobalDofsList_ ] :=  Module[{gg,elements, xx, reduNodes,eaux},
{elements, xx, reduNodes} = mesh;
eaux=elements//Flatten//DeleteDuplicates//Sort;
UglobSol[[Position[eaux,a][[1,1]] ]]
 ];



(* dummy prototypes of user's functions   *)

getUTraction[e_,edge_]:=Module[ { traction={0,0} },  (* user's function  *)
 If[ e< 0  && edge==1 , traction={0,0}];   traction  ];

getUCload[a_]:=Module[{R = {0,0} },If[a<0,R={0.0,0.0}]; R];  (* user's function  *)


getUDirichletBC[xx_,a_,i_]:= Module[{value =0, ifDirichlet=False },  (* user's function  *)
                             If[  xx[[2]] == 0 && i==8,  ifDirichlet = True ;  value=  0    ;       ];
                            { ifDirichlet, value}
  ];

getUElementType[xx_,e_] :=  Module[{},"CPE8P" ];  (* you can  write a function of coordinates and element number  *)

getUSeepageTensor[e_, xx_] := 0.01*{{1,0},{0,1}} ;   (* user's function
                                                  later  :=getPermeability[e , paramsVanGenuchten   ] {{1,0},{0,1}} ;   *)

getUStrain0[e_ ,xx_ ] := Module[{},{0,0,0}]  ;

getUStress0[e_ ,xx_ ] :=  Module[{},{0,0,0}] ;

getUBodyForce[e_ ,xx_ ] :=  Module[{},{0,0} ] ;

(* getUElasticConstants[e_, xx_] := Module[{}, { 100000.0,  0.0}  ];    *)

getUElasticPlaneStrainStiffness[e_, xx_] :=   Module[{Emod=100000.0,  nu = 0.0},
                                                         Emod/((1 + nu)*(1 - 2*nu)) {{1 - nu, nu, 0}, {nu, 1 - nu, 0}, {0,   0, (1 - 2*nu)/2}}  ] ;

whereUGlueCoincidigNodes[ a_, {x_, y_}] := Module[{}, a< 0 && y<100 ]; (* logical user's function called in RenumberMultipleCoincidingNodes*)

(* dummy prototypes of user's global variables    *)

listOfPinPairsU = {} ;     (*  a list of pairs of nodes. in each pair DOFs 1,2 will have identical values   *)

listOfPinPairsF = {} ;    (*  a list of pairs of nodes. in each pair all common DOFs  will have identical values   *)

listOfMPCEquations={};

GaussInt={3,1,3};    (* maxG, maxGredu, maxGRHS    to be changed to a user's funciton  because different for CPE4 and CPE8 if combined in a mesh *)

End[]
EndPackage[ ];

$Context = "FEM`Plane9el`"   ;


Print[ Style["You are in the context FEM`Plane9el`.  ",Bold] ];
Print[ Style["It provides the following functions:",Bold],"
         flattenBlockMatrix, splitToSquareBlocks                                                (*manipulations with matrices*)
         getNshape4, getNshape8, getNshape9                                                     (*shape functions*)
         getCPE3Mesh, getCPE4Mesh, getCPE8Mesh, getCPE9Mesh                                     (*mesh construction*)
         AppendMeshes, RenumberMultipleCoincidingNodes,showMesh                                 (*manipulations with meshes*)
         assignElementType, getDOFsList, DimensionsGlobOrig, AssembleThisElement                (*element type, local and global DOFs*)
         getNshape4dd, getNshape8dd, getNshape9dd, getNshape4ddHE                               (*shape functions and their derivatives*)
         getAllGPs,                                                                             (*Gauss integration accuracy*)
         getCartD, getNadS                                                                      (*cartesian derivatives*)
         getStiffSRI, getStiffR, getStiffEAS, getStiffHE, getStiffP                             (*element routines*)
         postProcessCPE,postProcessEAS, postProcessHE, postProcessCPEP                          (*postprocessing element routines*)
         canonicalFormOfMPCEquations, imposeDirichletAlgebraically, penalizeConstraints         (*imposing BC*)
         calculateGlobalMatrices, solveGlobalSystem                                             (*global system and its solution*)
         postProcessU, postProcessP, PlotPostProcessU                                           (*global postprocessing*)
 "];
Print[ Style["User may define following functions:",Bold],"
         getUElasticPlaneStrainStiffness[e_, xx_] =  {{,,},{,,},{,,}}                           (*  3x3  elastic  2D stiffness *)
         getUSeepageTensor[e_, xx_] := {{,},{,}}                                                (* 2x2 seepage tensor*)
         whereUGlueCoincidigNodes[ a, {x, y}] := x > y ;                                        (* logical whether to glue the meshes*)
         getUStrain0[e ,xx_ ] := {\!\(\*SubscriptBox[\"\[Epsilon]\", \"xx\"]\),\!\(\*SubscriptBox[\"\[Epsilon]\", \"yy\"]\),\!\(\*SubscriptBox[\"\[Gamma]\", \"xy\"]\)};                                                   (*IC - strain*)
         getUStress0[e ,xx_ ] := {\!\(\*SubscriptBox[\"\[Sigma]\", \"xx\"]\),\!\(\*SubscriptBox[\"\[Sigma]\", \"yy\"]\),\!\(\*SubscriptBox[\"\[Tau]\", \"xy\"]\)};                                                   (*IC - stress*)
         getUBodyForce[e ,xx_ ] :=  {\!\(\*SubscriptBox[\"f\", \"x\"]\),\!\(\*SubscriptBox[\"f\", \"y\"]\)};                                   (*body forces*)
         getUCload[a]
         getUTraction[e,  iedge]
         getUDirichletBC[ xx, a, i]
      "];
Print[ Style["User may define following global variables:",Bold],"
         GaussInt={maxG ,maxGredu ,maxGRHS};                                                     (*Gauss integration accuracy*)
         listOfPinPairsU = {{a1,b1}, { }, ...};                                                  (*BC - displacement pin*)
         listOfPinPairsF = {{a1,b1}, { }, ...};                                                  (*BC - pin with respect to all DOFs*)
         listOfMPCEquations = { {{k1, a1, i1}, {k2,a2,i2}, ...{0,0,0.02}} , { } , ...};           (*BC - MPC*)
      "];






