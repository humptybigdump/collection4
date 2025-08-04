(* ::Package:: *)

(*    meshing routines for Plane10el.m
 by A. Niemunis and I. Melikayeva 2013 -2020   *)
 


BeginPackage["FEM`Plane10M`",{"FEM`Plane10U`", "FEM`Plane10BasicTools`","FEM`Plane10xi`"}]


inPolyQ::usage=" inPolyQ[poly_, pt_]  is a general in/out Test. It returns True if the point pt lies inside the polygon poly. 
                      The module belongs to the Package Plane10M. ";

inPolyQQ::usage=" inPolyQQ[poly_, pt_]  is a general in/out Test. It returns True if the point pt lies inside the polygon poly. 
                      The module belongs to the Package Plane10M. ";
                      
AppendMeshes::usage = "Syntax: mesh12 = AppendMeshes[mesh1_, mesh2_] appends two pieces of mesh.  The SEQUENCE of arguments must be identical with
                       the sequence in which part-meshes were generated !   
                       Otherwise numbering in regionOutskirtNodes and  regionUSortedEdgeNodes will be spoiled 
                       A mesh consists of  {ele, xx, reduNodes} with the following meaning    
--------------------------
                      ele = consists of  lists of element node numbers listed CCW. The nodes of element Nr 122 are:  {n1,n2,n3,n4} = ele\[LeftDoubleBracket]122\[RightDoubleBracket]; 
                      xx  = a list of coordinates  for the global node numbers. The coordinates of node 99  are {x,y} = xx\[LeftDoubleBracket]99\[RightDoubleBracket]
                      reduNodes =   consists of pairs  {nodeOld, nodeNew} containing the number of reduced node before and after 
                                    RenumberMultipleCoincidingNodes[ ]. The value nodeOld is always larger than nodeNew. 
                                   In a mesh  generated from scratch, for example  mesh = getCPE8Mesh[xxBlock1,{ndivX,1},{ndivY,1}], 
                                   reduNodes is an empty list. 
--------------------------        
                      In AppendMeshes the corresponding lists are joined,  but before that, the node numbers  from mesh2  are increased by Length[ mesh1\[LeftDoubleBracket]2\[RightDoubleBracket] ].   
                      Similarly, the existing  reduNodes are increased (in mesh2) before being joined  to   reduNodes of mesh1.  
                      The numbering is also increased in the parts of  lists regionUOutskirtNodes   regionUSortedEdgeNodes. 
                      Both   regionUOutskirtNodes   regionUSortedEdgeNodes are global variables used for plots.  
                      The first two components of the list regionUOutskirtNodes are joined (the list becomes shorter).
                      The resulting first  component of regionUOutskirtNodes encircles  mesh12. 
                      Some internal nodes on the border between mesh1 and mesh2 must be removed in  RenumberMultipleCoincidingNodes.     \[IndentingNewLine]                      The components  in the original regionUOutskirtNodes corresponds to the sequence in which the partial meshes are created. 
                     The module belongs to the Package Plane10M.  ";

RenumberMultipleCoincidingNodes::usage = "Syntax:  mesh= RenumberMultipleCoincidingNodes[mesh12_ ]  removes  nodes with identical coordinates  \n\
		(to be used after mesh12 = AppendMeshes[mesh1_, mesh2_]).  Before removing one of coinciding nodes a user's function is called  \n\
		whereUGlueCoincidingNodes[ a,  xx[[a]]  ]. It is a logical function which returns False where coinciding nodes must  \n\
		remain despite the same position (for example for contact surface of for impermeable wall in CPE4P). 
        Each mesch:  mesh1, mesh2, mesh12, mesh   consists of three parts   {elements,xx,reduNodes} = mesh.      
--------------------------
                      ele = a list of element node numbers listed CCW. The nodes of element Nr 122 are:  {n1,n2,n3,n4} = ele\[LeftDoubleBracket]122\[RightDoubleBracket]; 
                      xx  = a list of coordinates  for the global node numbers. The coordinates of node 99  are {x,y} = xx\[LeftDoubleBracket]99\[RightDoubleBracket]
                      reduNodes =   consists of pairs  {nodeOld, nodeNew} containing the number of reduced node before and after 
                                    RenumberMultipleCoincidingNodes[ ]. The value nodeOld is always larger than nodeNew. 
                                   In a mesh  generated from scratch, for example  mesh = getCPE8Mesh[xxBlock1,{ndivX,1},{ndivY,1}], 
                                   reduNodes is an empty list. 
--------------------------        		 
		The function  RenumberMultipleCoincidingNodes[] modifies the elements (i.e. the connectivity table)  but it does not modify the list xx  of nodal coordinates.  \n\
		The a list  of  node pairs { oldNode, newNode }  is appended to  reduNodes.  
         The node numbers in regionUOutskirtNodes\[LeftDoubleBracket]1\[RightDoubleBracket] and in  regionUSortedEdgeNodes  are also updated  
         The module belongs to the Package Plane10M.   ";

assignElementType::usage = "Syntax: assignElementType[mesh_]  returns  ListOfElementTypes  with element types for each element in mesh  \n\
		Each element type is a string, e.g.  'CPE4SRI' . The assigments are performed calling user's function getUElementType[xx,e] :=  Module[{}, String[CPE4SRI] ]; \n\
		which returns e.g.  String[CPE4SRI]. The module belongs to the Package Plane10M.   ";
		
getCPE3Mesh::usage = " Syntax:  getCPE3Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_}, splitMethod_:1, OptionsPattern[] ] returns
		a piece of mesh  i.e. {elements,xx,{}} with CPE3 elements. The xxBlock may be defined by 4 or 8 block nodes.  
          If Option edgeNodeList -> True then the node numbers on each edge are printed. The module belongs to the Package Plane10M.    ";

getCPE4Mesh::usage = " Syntax:  getCPE4Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_}, OptionsPattern[] ] returns
		a piece of mesh i.e. {elements,xx,{}} with CPE4 elements.  The xxBlock may be defined by 4 or 8 block nodes.  
          If Option edgeNodeList -> True then the node numbers on each edge are printed. The module belongs to the Package Plane10M.  ";

getCPE6Mesh::usage = "Syntax: getCPE6Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_},   splitMethod_:1,  OptionsPattern[] ] returns
		a piece of mesh  i.e. {elements,xx,{}} with CPE6 elements. The xxBlock may be defined by 4 or 8 block nodes.  
          If Option edgeNodeList -> True then the node numbers on each edge are printed.  The module belongs to the Package Plane10M.  ";

getCPE8Mesh::usage = " Syntax:  getCPE8Mesh[xxBlock_,{ndivX_, qdivX_}, {ndivY_, qdivY_},  OptionsPattern[] ] returns
		a piece of mesh i.e. {elements,xx,{}} with CPE8 elements. The xxBlock may be defined by 4 or 8 block nodes.  
          If Option edgeNodeList -> True then the node numbers on each edge are printed. The module belongs to the Package Plane10M. ";

getCPE9Mesh::usage = " getCPE9Mesh[xxBlock_,{ndivX_, qdivX_}, {ndivY_, qdivY_},   OptionsPattern[] ] returns
		a piece of mesh i.e. {elements,xx,{}} with CPE9 elements. The xxBlock may be defined by 4 or 8 block nodes.  
          If Option edgeNodeList -> True then the node numbers on each edge are printed. The module belongs to the Package Plane10M. ";

sortEdgeNodes::usage= "sortEdgeNodes[ edgeNodes, xx ] sorts and  prints the lists of node numbers edgeNodes  for four edges. Nodes are sorted 
                 by increasing coordinates x or y from xx={{x1,y1}, {x2,y2}...} .The module belongs to the Package Plane10M.  "; 	

getxxActive::usage = "Syntax xxActive = getxxActive[mesh_] returns xx with the reduNodes dropped (backwards). 
                    The module belongs to the Package Plane10M. ";

outskirtNodeQ::usage = "Syntax outskirtNodeQ[ mesh_, i_  ] returns True if the node i lies on the edge of the region.  
          The test is based on the number of elements containing i as a conrer node and the    number of elements containing 
           i as  a  mid-side node. Hence  outskirtNodeQ works well on nice regular meshes only as created by 
----------------------------------
               getCPE4Mesh     getCPE8Mesh  getCPE9Mesh
------------------------------------ 
           It cannot work on triangular meshes created by   getCPE3Mesh  or  by   getCPE6Mesh.   
          The module belongs to the Package Plane10M.   "; 
          
  outskirtSequencer::usage= "outskirtSequencer[mesh_ ]  is needed internally to sort the  nodes from regionUOutskirtNodes\[LeftDoubleBracket]1\[RightDoubleBracket] CCW. 
   It is necessary in  AppendMeshes[] only.  The  regionUOutskirtNodes\[LeftDoubleBracket]1\[RightDoubleBracket] from a single meshed region Block are CCW already. 
    The module   outskirtSequencer[] is called by AppendMeshes[] 
     The module belongs to the Package Plane10M.   ";  



(* ============================================== executables are private ==================================================================================== *)
Begin["`Private`"]


Options[getCPE3Mesh]  = {printEdgeNodes -> False};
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
    
    edgeNodes={Flatten[Table[icol+1, {icol, 0, ndivX}],1],
               Flatten[Table[(irow+1)*(ndivX+1), {irow, 0, ndivY}],1],
               Flatten[Table[ndivY*(ndivX+1)+icol+1, {icol, 0, ndivX}],1],
               Flatten[Table[irow*(ndivX+1)+1, {irow, 0, ndivY}],1]};
   sortEdgeNodes[ edgeNodes, xx, print ->  OptionValue[printEdgeNodes] ] ;  
{elements,xx,{}} ];


Options[sortEdgeNodes]  = {print -> False};
  sortEdgeNodes[ edgeNodes_, xx_ , OptionsPattern[] ] := Module[{bottom,right, top,left}, 
  bottom  = Sort[ edgeNodes[[1]] ,  xx[[#1,1]]  < xx[[#2,1]] & ]   ;
    right  = Sort[ edgeNodes[[2]] ,  xx[[#1,2]]  < xx[[#2,2]] & ]   ;        
    top  = Sort[ edgeNodes[[3]] ,  xx[[#1,1]]  < xx[[#2,1]] & ]   ;
    left  = Sort[ edgeNodes[[4]] ,  xx[[#1,2]]  < xx[[#2,2]] & ]   ;                   
   AppendTo[ regionUOutskirtNodes,  (  bottom~Join~right ~Join~Reverse[top]~Join~Reverse[left]  )] ;   (* a global variable used in plots *) 
   AppendTo[ regionUSortedEdgeNodes, { bottom,right ,top, left} ] ;  (* a global variable may be used in MPC *) 
   If[OptionValue[print], 
   Print[" regionUSortedEdgeNodes = ", regionUSortedEdgeNodes ];    
   Print["  regionUOutskirtNodes =",  regionUOutskirtNodes] ;       
   ]; 
 ]; 



Options[outskirtSequencer]  = {verbose -> False}; 
outskirtSequencer[ ele_, xx_ ,  OptionsPattern[] ] := Module[{outskirtEle,  pairsEle, pairsEleNum, pairs1, pairs, seq, np , 
                                                     nall,nodes,a,b, begin,niter, innerNodes,   e},
(*{ele ,xx}= mesh\[LeftDoubleBracket]1;;2\[RightDoubleBracket]; *)
oV = OptionValue[verbose]; 
  If[Length[ele] < 250 , Print[" Warning: sequencer of outskirt is still fragile and may give wrong result for ugly or rough meshes" ]]; 
outskirtEle = Select[ele,  Length[ Intersection[#, regionUOutskirtNodes[[1]]]  ] >0&]; (* element must contain at leas one boundary node *)
(* outskirtEleNum =( Position[ele,  # ] &  /@ outskirtEle ) // Flatten;  *) 
pairsEle =  Select[  Subsets[ outskirtEle ,{2} ]   , Length[  Intersection[#[[1]], #[[2]] ]   ] >1&     ]; (* el pairs with 2 or more commom nodes *)
pairsEleNum ={ Position[ele, #[[1]] ] ,  Position[ele, #[[2]] ]  }& /@  pairsEle; 
pairs1= Partition[  Flatten[ pairsEleNum  ] ,2 ]; (* pairs of element numbers *)
pairs= pairs1 ; 
 If[oV, Print[ " unsorted list of element number  pairs: pairs1  = ", pairs1]];
   
seq = pairs[[1]];  (* start building a CCW sequence of elements pairs \[Rule] seq  *)
 pairs = DeleteCases[  pairs , x_/; x==  pairs[[1]] ]; 
 
Do[
 e = seq[[-1]];   
  If[oV, Print[ " e  = ",e, "   seq=",seq  ]   ];
 np = Select[  pairs ,  MemberQ[ #,  e ]& ] // Flatten; 
   If[oV, Print[ " e  = ",e, "   seq=", seq , "  np=",   np ]   ];
 If[Length[np] == 0, Print["sequencer error: cannot find the next pair containing element e=",e  ] ; Abort[] ]; 
 pairs = DeleteCases[  pairs , x_/; x==  np  ]; 
If[e == np[[1]] , AppendTo[seq, np[[2]]],   AppendTo[seq, np[[1]]]]; 
,{i,1,  Length[pairs1]-2}
 ]; 
  
If[ oV, Print[ " sequence of boundary elements = ", seq  ] ]; 
 nall  =   ele[[ # , 1;;4]] &    /@ seq     ;   innerNodes = Complement[  Range[Length[xx]]  ,  regionUOutskirtNodes[[1]]   ];  
nodes = DeleteCases[  nall, x_ /;     MemberQ[ innerNodes, x] ,2] ;  
If[ oV, Print[ " unsorted boundary nodes  = ", nodes   ] ]; 
Do[  
      a = nodes[[ i ]]   ; b = nodes[[i+1]]; niter=0; 
       Label[begin];
      If[Last[a] ==  First[b] ,  nodes[[i]] =a; nodes[[i+1]]=b;  Continue[]  ];
     If[  Length[a]==1  && Length[b] == 1,   Continue[]  ];
(*      Print["modify  i = ", i, " a= ",a,"   b=",b ];   *)
       If [niter > 3 , Print[" cannot match nodes between elements ", seq[[i]] , " and ", seq[[i+1]]  ] ; Abort[]];    
      If[ Length[a] ==3  &&  Length[b] ==3 ,   Print[ " sequencer: cannot handle neighbour elements with 3 edge corners each "]; Abort[] ]; 
      If[ i==1 && Length[a] ==3  &&  Length[b] ==2 , a=  RotateLeft[a];niter+=1;  Goto[begin]   ];
       b=  RotateLeft[b];niter+=1;  Goto[begin]   ;     
,{i,1, Length[nodes] -1 }];
nodes // Flatten   //DeleteDuplicates 
  ];



Options[getCPE4Mesh]  = {printEdgeNodes -> False};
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
   edgeNodes={Flatten[Table[icol+1, {icol, 0, ndivX}],1],
               Flatten[Table[(irow+1)*(ndivX+1), {irow, 0, ndivY}],1],
               Flatten[Table[ndivY*(ndivX+1)+icol+1, {icol, 0, ndivX}],1],
               Flatten[Table[irow*(ndivX+1)+1, {irow, 0, ndivY}],1]};
    sortEdgeNodes[ edgeNodes, xx, print ->  OptionValue[printEdgeNodes] ] ;              
{elements, xx, {}} ];



Options[getCPE6Mesh]  =  {printEdgeNodes -> False};
getCPE6Mesh[xxBlock_, {ndivX_, qdivX_}, {ndivY_, qdivY_},   splitMethod_:1,  OptionsPattern[] ]:=Module[
{elements,elements9,xx,reduNodes},
{elements9,xx,reduNodes} = getCPE9Mesh[xxBlock,{ndivX, qdivX}, {ndivY, qdivY} ];
 slash[{a1_,a2_,a3_,a4_,a5_, a6_,a7_,a8_,a9_}]:={{a1,a2,a3,a5,a6,a9},{a1,a3,a4,a9,a7,a8}};
 backslash[{a1_,a2_,a3_,a4_,a5_, a6_,a7_,a8_,a9_}]:={{a1,a2,a4,a5,a9,a8},{a2,a3,a4,a6,a7,a9}};
 If[splitMethod==1,elements=Flatten[Map[     slash,elements9],1]];
 If[splitMethod==2,elements=Flatten[Map[backslash,elements9],1]];
{elements,xx,reduNodes}
];



Options[getCPE8Mesh]  =  {printEdgeNodes -> False};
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
 
   edgeNodes={Flatten[Append[Table[icol+1, {icol, 0, ndivX}],lastCorner+Table[i,{i,1,ndivX}] ],1],
              Flatten[Append[Table[(irow+1)*(ndivX+1), {irow, 0, ndivY}],lastmidSideHoriz+Table[ ndivX+1+(ndivX+1) j,{j,0,ndivY-1} ]],1],
              Flatten[Append[Table[ndivY*(ndivX+1)+icol+1, {icol, 0, ndivX}],lastCorner+Table[i+ndivX *ndivY,{i,1,ndivX}] ],1],
              Flatten[Append[Table[irow*(ndivX+1)+1, {irow, 0, ndivY}],lastmidSideHoriz+Table[1+(ndivX+1) j,{j,0,ndivY-1} ] ],1]};
    sortEdgeNodes[ edgeNodes, xx, print ->  OptionValue[printEdgeNodes] ] ;  
 
{elements8,xx,{}}
];


Options[getCPE9Mesh]  = {printEdgeNodes -> False};
getCPE9Mesh[xxBlock_,{ndivX_, qdivXo_}, {ndivY_, qdivYo_},   OptionsPattern[] ]:=Module[
   {xis,xx,elements4,elements9=Array[Array[0&,9]&,ndivX ndivY],lastCorner,lastmidSideHoriz,xisCorner,
   xismidSideHoriz={},xismidSideVert={},xisMiddle={},e,col,row,i,j,blockSize,midSideHoriz,midSideVert,l1y,l1x,lastmidSideVert,middles,edgeNodes,
    qdivX , qdivY },
     If[Abs[ qdivXo - 1 ]< 10^-6, qdivX = 1 , qdivX = qdivXo ]; 
     If[Abs[ qdivYo - 1 ]< 10^-6, qdivY = 1 , qdivX = qdivXo ];  
     blockSize = Length[xxBlock] ;
     If[blockSize !=4 && blockSize !=8 ,Print["only quadrilateral 4- or 8-nodal Blocks are implemented"];Abort[]];
     elements4=Flatten[Table[{(row-1) (ndivX+1)+col,(row-1) (ndivX+1)+col+1,row (ndivX+1)+col+1,row (ndivX+1)+col},{row,1,ndivY},{col,1,ndivX}],1];
     lastCorner=(ndivX+1)*(ndivY+1);
     midSideHoriz=lastCorner+ Table[i+ndivX*j ,{j,0,ndivY},{i,1,ndivX}];
     lastmidSideHoriz=lastCorner+ndivX (ndivY+1);
     midSideVert=lastmidSideHoriz+Table[ i+(ndivX+1)*j,{j,0,ndivY-1},{i,1,ndivX+1}  ];
     lastmidSideVert=lastmidSideHoriz+(ndivX+1)* ndivY;
     middles = lastmidSideVert + Table[ i + ndivX*j,{j,0,ndivY-1},{i,1,ndivX} ] ;
   
  If[ qdivX == 1 && qdivY == 1, xisCorner =   Flatten[N[  Table[{-1+2*i/ndivX, -1+2*j/ndivY}, {j, 0, ndivY}, {i, 0,  ndivX}]], 1];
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
      sides = Partition[ xismidSideVert, ndivX+1]  ;
     Do[ AppendTo[ xisMiddle , (Drop[ sides[[i]] ,1]+ Drop[ sides[[i]] ,-1])/2 ], {i,ndivY} ]; xisMiddle = Flatten[ xisMiddle ,1] ;
     xis=Flatten[{xisCorner,xismidSideHoriz,xismidSideVert,xisMiddle},1];

     elements9=Array[Array[0&,9]&,ndivX ndivY];
    Do[ e=(row-1) ndivX+col;
     elements9[[e]]=Flatten[{elements4[[e]],midSideHoriz[[row,col]],midSideVert[[row,col+1]],midSideHoriz[[row+1,col]],midSideVert[[row,col]],middles[[row,col]]  }],
      {row,1,ndivY}, {col,1,ndivX}];
   If[ blockSize == 4,  xx = Map[Sum[getNshape4[i, #] *xxBlock[[i]], {i, 1, 4}] &, xis] ];
   If[ blockSize == 8,  xx = Map[Sum[getNshape8[i, #] *xxBlock[[i]], {i, 1, 8}] &, xis] ];
 
   edgeNodes={Flatten[Append[Table[icol+1, {icol, 0, ndivX}],lastCorner+Table[i,{i,1,ndivX}] ],1],
              Flatten[Append[Table[(irow+1)*(ndivX+1), {irow, 0, ndivY}],lastmidSideHoriz+Table[ ndivX+1+(ndivX+1) j,{j,0,ndivY-1} ]],1],
              Flatten[Append[Table[ndivY*(ndivX+1)+icol+1, {icol, 0, ndivX}],lastCorner+Table[i+ndivX *ndivY,{i,1,ndivX}] ],1],
              Flatten[Append[Table[irow*(ndivX+1)+1, {irow, 0, ndivY}],lastmidSideHoriz+Table[1+(ndivX+1) j,{j,0,ndivY-1} ] ],1]};
    sortEdgeNodes[ edgeNodes, xx, print ->  OptionValue[printEdgeNodes] ] ;      
{elements9,xx,{}}
];



inPolyQ[poly_, pt_] := Graphics`PolygonUtils`PointWindingNumber[poly, pt] =!= 0  ;
inPolyQQ[poly_, pt_] := Graphics`Mesh`InPolygonQ[poly, pt]; 


(*Append meshes*)
AppendMeshes[mesh1_, mesh2_] :=  Module[{ele1, ele2, ele3, ele, xx1, xx2, xx, n1, reduNodes1, reduNodes2, reduNodes, r1,r2,bottom,right,top,left},
  {ele1 , xx1 , reduNodes1 }= mesh1 ;
  {ele2 , xx2 , reduNodes2 }= mesh2 ;
  xx = Join[xx1, xx2];
  n1 = Length[xx1];
  ele2 = (# + n1 &) /@ ele2; 
   r1 = regionUOutskirtNodes[[1]];
   r2  = regionUOutskirtNodes[[2]]; 
   r2 = (# + n1 &) /@ r2; 
   regionUOutskirtNodes[[1]] = (r1 ~Join~ r2)  ;    (*  some outskirt nodes may  lie now  inside the region  see  RenumberMultipleCoincidingNodes  *)
   regionUOutskirtNodes= Drop[regionUOutskirtNodes,{2}];   (* a common outskirt of both meshes is created *)      
   {bottom,right,top,left}  = regionUSortedEdgeNodes[[2]];  
    bottom = (# + n1 &) /@ bottom;   right = (# + n1 &) /@ right; 
    top= (# + n1 &) /@ top;          left = (# + n1 &) /@ left;
    regionUSortedEdgeNodes[[2]] =  {bottom,right,top,left} ;   (* original definition of sides is preserved *)    
  reduNodes2 = (#  + {n1 ,n1} &) /@ reduNodes2;       (* red redefined 28.5.2020 *)
  reduNodes = Join[reduNodes1, reduNodes2];
  ele = Join[ele1, ele2];
   {ele, xx, reduNodes} 
   ];


(*Renumbering nodes on element-lists under conditions   turbo    *)
Options[RenumberMultipleCoincidingNodes]  = {verbose -> False, useSequencer -> True }; 
RenumberMultipleCoincidingNodes[mesh_ ,   OptionsPattern[]  ] :=  Module[{xx, ele, reduNodes, n, dx, a, b,reduRules, oV,oSeq},
  oV = OptionValue[verbose];
  oSeq = OptionValue[useSequencer];
  {ele, xx, reduNodes} = mesh; n = Length[xx];
  Do[ If[ Not[ whereUGlueCoincidingNodes[ a,  xx[[a]]  ]], Continue[]  ] ;     (* a is the lower node number *)
       Do[  dx = xx[[a]]- xx[[b]];                          (* the higher node number b will be replaces by the lower number a in the list ele *)
          If[dx.dx < 0.0001, AppendTo[reduNodes, {b,a} ]; (ele = ele /. b -> a)]
       , {b, a+1, n} ]   (* redefinition of red 28.05.2020 *)
  ,{a,1,n-1}];   
  reduRules = Rule[#[[1]],#[[2]]] & /@  reduNodes; 
  regionUOutskirtNodes[[1]] = regionUOutskirtNodes[[1]] /. reduRules; 
  regionUSortedEdgeNodes  =  regionUSortedEdgeNodes  /. reduRules;    
  regionUOutskirtNodes[[1]] =  Select[  regionUOutskirtNodes[[1]]  , outskirtNodeQ[ele, #]&  ];  
  If[ oV  , Print[ "RenumberCoincidingNodes just before calling outskirtSequencer[] " ] ] ;
  If[ oSeq  ,  regionUOutskirtNodes[[1]] = outskirtSequencer[  ele, xx , verbose ->  oV ]  ]; 
  {ele, xx, reduNodes}
  ];


outskirtNodeQ[ ele_, i_  ] := Module[ {  nnode,  iC , iM,out}, 
If[Length[ele] <  1, Print[" Warning:  outskirtNodeQ called with empty mesh "] ]; 
nnode =  Length[ ele[[ 1]] ] ;  
If[ nnode==  3 ||nnode==  6   ,  Print[ "Warning: outskirtNodeQ  cannot handle triangular element"  ] ] ; 

If[ nnode ==   8 ||  nnode == 9, 
iC =  Count[  ele[[All, 1;;4]] ,i ,2];  (* corner nodes *)
iM   = Count[  ele[[All, 5;;8]] ,i ,2 ];  (* mid-side nodes *)
out =(0 < iC  <4  &&  iM == 0) || ( iC == 0 && iM ==1) ;
] ; 
If[ nnode ==   4, 
iC =  Count[  ele[[All, 1;;4]] ,i ,2 ]; 
out = 0< iC  < 4;
] ; 
out
];


assignElementType[mesh_] :=  Module[{ListOfElementTypes,type, xxGC, elements, xx, reduNodes, nel,xxe,nnode,e,
                             possibleTypes={"CPE4R","CPE8R","CPE9R","CPE3SRI","CPE4SRI","CPE8SRI","CPE9SRI","CPE4EAS","CPE4HE","CPE4P","CPE8P","Cu8p4w9",
                                              "CAX3SRI","CAX4R","CAX8R","CAX9R","CAX3SRI","CAX4SRI","CAX8SRI","CAX9SRI" ,"CPE3P","CPE6P"}},    
{elements, xx,reduNodes} = mesh;  
 nel = Length[elements];
ListOfElementTypes = {};
   Do[ xxe = xx[[#]] & /@ elements[[e]]; nnode= Length[xxe]; xxGC=(Plus @@ xxe)/nnode;
       type=  getUElementType[ xxGC ,e ] ;
       (* If[ Not[MemberQ[possibleTypes, type]],  Print[ "Error in assignElementType: unknown  user type ", type ," assigned to element e =",e   ]; Abort[]; ]  ; *) (* otherwise too slow *)
       AppendTo[ ListOfElementTypes,  type];
    ,{e,1,nel}
];
{nDim,nodeGlobalDofsList} = DimensionsGlobOrig[mesh, ListOfElementTypes ];  (* set twp global dimensions *)
ListOfElementTypes
];


getxxActive[mesh_] :=Module[ {elements,xx,reduNodes,nRedu, xxActive} ,  (*returns xx with the reduced nodes dropped (backwards) *)
{elements,xx,reduNodes}=mesh;
xxActive=xx;
nRedu=Length[reduNodes];
If[nRedu>0,Do[xxActive=Drop[xxActive,{reduNodes[[i,1]]}],{i,nRedu,1,-1}]];
xxActive
] ;


End[]
EndPackage[ ];
$Context = "FEM`Plane10M`";

Print[ Style["You are in the context FEM`Plane10M` that provides",Bold],"
         inPolyQ
         getCPE3Mesh, getCPE4Mesh, getCPE6Mesh, getCPE8Mesh, getCPE9Mesh                        (*mesh construction*)
         AppendMeshes, RenumberMultipleCoincidingNodes                                          (*manipulations with meshes*)
         assignElementType                                                                      (*element type*)
         getxxActive
         outskirtSequencer and list regionUOutskirtNodes regionUSortedEdgeNodes  (* new 2021 *)   
 "];
