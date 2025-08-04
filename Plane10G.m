(* ::Package:: *)

(*  Graphics for the package Plane10el
   by A. Niemunis and I. Melikayeva 2013 -2020
	 Needs : Plane10U,  Plane10FE,  Plane10BasicTools
	*)


BeginPackage["FEM`Plane10G`",{"FEM`Plane10BasicTools`","FEM`Plane10U`","FEM`Plane10FE`"} ]


showMesh::usage = "Syntax: showMesh[ {elements_, xx_ , redu_}, OptionsPattern[] ]   \n\
plots the mesh = {elements, xx, redu}  with default options  
---------------
 nodeLabels -> False, elementLabels -> False, withAxes-> True , withBC -> False, withMPC -> False , withBoundary -> False, 
 withGlue -> False  , verbose-> False 
---------------
withGlue is fragile: 1) it works only if  whereUGlueCoincidingNodes[a_,{x_,y_}]  is not relying on the node number  a 
                     2) conditions on x and y should describe a closed region 
The module belongs to Package Plane10G."; 

showElement::usage = "Syntax: showElement[mesh_, ie_,   OptionsPattern[] ] plots a single element number ie and its nodes    
using default Options  elementLabels -> True, nodeLabels -> True  GaussPoints -> {{}}.    
For triangle elements (CPE3, CPE6) only corners with {L1,L2,L3} will be used as shape functions.    
For rectancular elements 4,8, or 9 shapes are used.   You must have a valid mesh  = {elements, xx, redu}  to plot an element. 
 The default options are:  nodeLabels -> True, elementLabels -> True, gaussPoints -> {{}}     
If you don't have a mesh but just one elemement with local numbering  and coordinates xxe you must create a  a temporary mesh 
consisting of a single element, for example  miniMesh = { {{1,2,3,4,5,6}} , xxe, {}  }. 
The module belongs to Package Plane10G.";

showElementEigenmode::usage = "showElementEigenmode[mesh_, ie_, Kel_, imode_, OptionsPattern[]]  plots the Eigenmode  imode from the stiffness matrix Kel  \n\
The only  option is  noRigid -> False (per Default). If you set it to True then  dyads of three rigid movements  will be added to Kel. 
The command showElementEigenmode  can be used to plot the eigenmode corresponding to the lowest eigenvalue (apart from rigid movement) by choosing imode = -1
The module belongs to Package Plane10G. ";

plotPostProcessU::usage = "Syntax:  gg= plotPostProcessU[mesh_,Uglobsol_,outputGl_,FieldNumber_, scalingFactor_: 1, , OptionsPattern[]   ]
obtains coordinates of  nodes and their their displacements  {x,y,ux,uy} = Transpose[ outputGl] [[1;;4]];
----------------
the default options are 
xxuu -> {1,2,3,4} (*obsolete*)
withBC -> False , 
withMPC -> False , 
withGP -> False ,
interpolationOrder -> 0 (* for RangeFunction *)
-------------------
Moreover a scalar field outputGl[[FieldNumber]] is an argument  to be contour-plotted  over deformed mesh.
The dafault option pattern is xxuu -> {1,2,3,4}. These numbers are positions of {x,y,ux,uy} in the components of the list outputGl 
Returns graphics. The module belongs to Package Plane10G. ";

plotPostProcessP::usage = "Syntax:  gg = plotPostProcessP[mesh_,PGlobsol_,outputGl_, OptionsPattern[] ]
The following options are set by default 
-------------------
 scalingFactor -> 1, nContours -> 40, streamLines -> True  
-----------------
Each record of outputGl contains {x,y,v1,v2} at a single GP. v1,v2=velocities. 
The first  graphics  g1  is a  ListContourPlot  of triples  extracted from  xx  and PGlobSol, i.e. assuming all nodes have pore pressure.
The second graphics  g2  consists of the arrowheads of seepage velocity calculated by postProcessCPEP[e,...].
It is recommended to plot just a single vector per element i.e. set maxG=1 in  the  triple GaussInt.
Returns graphics. The module belongs to Package Plane10G. ";

sectionPlot::usage=" usage sectionPlot[ outputGl_, f_, t_, n_ ] plots displacements and all GP values along straight line from f to t 
     using n discrete points.  Uses the private function myDist[]  in weighting coefficients of the neighbours.  
      Depending on the length of the output record the followin the data is interpreted and plotted as follows      
 --------------
  plane strain=10:    x,y,    ux,uy,    epsxx,epsyy,gammaxy,          sigxx,sigyy,sigxy\!\(\*
StyleBox[\" \", \"InformationUsageText\",\nStripOnInput->False,\nLineSpacing->{1.5, 1.5, 3.}]\) 
  axisymmetric= 12:   r,z,     ur,uz,   epsrr,epstt,epszz,gammarz,   sigrr,sigtt,sigzz,sigrz    
  seepage = 5:        x,y,     wx, wy,  pp *)
----------------
    The default option   withGP -> True means that the GP with the section line are plotted. 
    The module and the functions myDist[]  belong to Package Plane10G. "; 


xxpoly::usage = " deformed outskirt ";  
debug::usage = " a global variable used for debugging "; 
wrapped::usage = " wrapped[regionFunction_]:={RegionFunction\[Rule]regionFunction}; enables usage of pure function via RegionFunction in ListContouorPlot ";


(* ============================================== executables are private ==================================================================================== *)
Begin["`Private`"]

Options[showMesh]  = { nodeLabels -> False, elementLabels -> False, withAxes-> True , withBC -> False , withMPC -> False , withBoundary -> False, withGlue -> False , verbose -> False};
showMesh[ mesh_, OptionsPattern[] ] :=
   Module[{z={}, elNames={}, zz, lines, nodeNames ={},  a, nelem, nnode, enods, nL, eL,x,y,xm,ym,xM,yM,dx,dy,
   radius, disks,allMPC, linesMPC,ip1,ip2 ,g1,g2,g3,g4,g5,g6, elements, xx , reduNodes ,xxBoundary,oV},
   oV = OptionValue[verbose]; 
   {elements, xx , reduNodes} = mesh; 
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
   If[ OptionValue[nodeLabels] , nodeNames = Table[Text[a, xx[[a]]], {a, 1, Length[xx]}]     ];
    nodeNames = Select[nodeNames,Not[MemberQ[reduNodes[[All,1]], #[[1]]]]&];                                               (* redefinition of reduNodes 28.05.2020 *)
   If[oV, Print["in showMesh before g1 "]]; 
    g1= {}; 
    g1 = Show[Graphics[{Darker[White], lines, Black,  nodeNames , Red,  elNames} ],  TextStyle -> {FontSize -> 14}, AspectRatio -> Automatic];
   
     If[oV, Print["in showMesh before g2 "]]; 
     If[ OptionValue[withAxes] ,
    {xm,xM} = MinMax[ xx[[All,1]] ];  {ym,yM} = MinMax[xx[[All,2]]];
     dx= (xM-xm)/20;  dy= (yM-ym)/20; xm-=dx; ym-=dy; xM+=dx; yM+=dy; (*margins*)
    g2 = Plot[ yM  , {x,xm,xM}, PlotRange-> {ym, yM}, AxesLabel-> {"x","y"}, AspectRatio-> Automatic ,PlotStyle->  White];
    , g2={}
    ];
    
    If[oV, Print["in showMesh before g3 "]]; 
    radius =((Max[#] - Min[#] & /@  Transpose[ xx ] )// Max)/170 ; 
    If[ OptionValue[withBC] , 
    disks = {Red}; 
    Do[  If[ getUDirichletBC[xx[[a]], a, 1][[1]] , AppendTo[disks,  Disk[ xx[[a]] , radius , { Pi/2, -Pi/2} ] ]   ]; 
         If[ getUDirichletBC[xx[[a]], a, 2][[1]] , AppendTo[disks,  Disk[ xx[[a]] , radius , {-Pi , 0} ] ]   ];
         If[ getUDirichletBC[xx[[a]], a, 8][[1]] , AppendTo[disks,  Disk[ xx[[a]] , radius              ] ]   ];
    ,{a ,1, Length[xx]}];
    g3 = Graphics[disks];
    ,g3={}
    ]; 
     If[oV, Print["in showMesh before g4 "]]; 
    If[ OptionValue[withMPC] , 
    allMPC = listOfPinPairsU ~Join~ listOfPinPairsF; 
    linesMPC = {Blue , PointSize[radius/5]}; 
    Do[ {ip1,ip2} = allMPC[[ip]]; 
      AppendTo[linesMPC, Line[ {xx[[ip1]] , xx[[ip2]] } ]  ];
       AppendTo[linesMPC, Point[ {xx[[ip1]] , xx[[ip2]] } ]  ];
    ,{ip,1,Length[allMPC]} ]; 
    g4 = Graphics[linesMPC] 
    ,g4= {}
    ];   
    
     If[oV, Print["in showMesh before g5 "]]; 
    If[ OptionValue[withBoundary] ,  
       xxBoundary =    ( xx[[#]] & /@   Flatten[regionUOutskirtNodes[[1]] ,1] ); 
      g5 = Graphics[ {  PointSize[Large],   Point[ xxBoundary] }  ] ;  
      , g5={}];
      If[oV, Print["in showMesh before g6 "]];   
    If[ OptionValue[withGlue] ,  
        g6 =  Region[ RegionBoundary[ ImplicitRegion[ whereUGlueCoincidingNodes[1,{x,y}], {x,y}] ] ];    
      , g6={}];  
      If[oV, Print["in showMesh before  Show[ { g2,g1,g3,g4,g5,g6 } ] "]];     
   Show[{ g2,g1,g3,g4,g5,g6 }]
];


(* plot  a single  element from a mesh. if you have just one elemement with given coordinates you must construct a miniMesh = { {{1,2,3,4,5,6}} , xxe, {}  } *)
Options[showElement] = {   nodeLabels -> True, elementLabels -> True, gaussPoints -> {{}}   };
showElement[mesh_, ie_,   OptionsPattern[] ] := Module[
  {elements, xx, xxe, xxC, nnode, nodes, nG, nDim, LLLs, path, xxpath, g1,g2, g3,shift, xxG, x, e, koniec, elNames, nodeNames, plotGauss,xiG, bezier,xm},
  If[ 0 < ie < Length[ mesh[[1]]  ] +1, Null, Print[ "  element number =" , ie, "does not exist in the given mesh" ]; Abort[]  ]; 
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

  g1 = {} ;
  If[nnode==3 || nnode==4, g1= Graphics[{Line[xxpath], PointSize[Large],Orange , Point[xxpath],  Red , Point[xxpath[[1]]]  }] ];
  If[nnode==8||nnode==9, bezier = {}; Do[ xm = (xxpath[[ i ]] +xxpath[[i+2]] )/2;   AppendTo[ bezier, { xxpath[[ i ]],  xm + 2*((xxpath[[i+1]]- xm)) ,xxpath[[i+2]] }],{i,1,7,2} ];
      g1= Graphics[{BezierCurve[bezier[[1]] ], BezierCurve[bezier[[2]] ], BezierCurve[bezier[[3]] ],BezierCurve[bezier[[4]] ] , PointSize[Large],Orange , Point[xxpath],  Red , Point[xxpath[[1]]]  }];
      ];
   If[nnode==6, bezier = {}; Do[ xm = (xxpath[[ i ]] +xxpath[[i+2]] )/2;   AppendTo[ bezier, { xxpath[[ i ]],  xm + 2*((xxpath[[i+1]]- xm)) ,xxpath[[i+2]] }],{i,1,5,2} ];
      g1= Graphics[{BezierCurve[bezier[[1]] ], BezierCurve[bezier[[2]] ], BezierCurve[bezier[[3]] ], PointSize[Large],Orange , Point[xxpath],  Red , Point[xxpath[[1]]]  }];
      ];
  elNames = {}; nodeNames = {};
	 xiG =	OptionValue[gaussPoints] ;
	If[  Length[ Flatten[ xiG ]] > 0, plotGauss= True; {nG, nDim} = Dimensions[xiG];   If[nDim == 3, LLLs = xiG],    plotGauss=False ] ;
	If[ OptionValue[elementLabels] ,    elNames = { Text[ie, (Plus@@xxe)/nnode] }];
  If[ OptionValue[nodeLabels] ,    nodeNames =    Table[Text[ Style[ nodes[[a]], Red ], xxe[[a]] + shift  ], {a, 1, nnode}]
     ];
  g2 = Graphics[ nodeNames ~Join~ elNames ];
  g3=Graphics[]; If[!plotGauss, Goto[koniec]];
  xxG = {};
  Which[nnode == 3, xxC = xxe[[#]] & /@ {1, 2, 3};   Do[AppendTo[xxG, LLLs[[iG]] . xxC], {iG, 1, nG}],
   nnode == 6,    xxC = xxe[[#]] & /@ {1, 2, 3};    Do[AppendTo[xxG, LLLs[[iG]] . xxC], {iG, 1, nG}],
   nnode == 4, {x, e} = xiG;    Do[AppendTo[xxG, getNshape4dd[x, e][[1]] . xxe], {iG, 1, nG}],
   nnode == 8, {x, e} = xiG;    Do[AppendTo[xxG, getNshape8dd[x, e][[1]] . xxe], {iG, 1, nG}],
   nnode == 9, {x, e} = xiG;    Do[AppendTo[xxG, getNshape9dd[x, e][[1]] . xxe], {iG, 1, nG}]];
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


myDist[a_, b_] := Norm[a[[1 ;; 2]] - b[[1 ;;2]] ] ;     



Options[sectionPlot] = {withGP -> True, vecScale -> 1.0 , verbose -> False};
sectionPlot[ outputGl_,  from_, to_, n_,  OptionsPattern[]  ] := Module[ {neis, dneis, dneisI, dneisIT,  pts, thisPt, xi, Lxi,  unitTangent,dataTan,  dataNorm,
                          recordLength,sectionData,rec, g0,g1,g2,g3, ovScale, ww,   nneis = 3 , normalCCW,  mindist = 0.01},   
oV = OptionValue[verbose]; 
pts  =  Subdivide[ from,to, n]; 
Lxi =  Norm[to-from];
xi=   Subdivide[  Lxi, n];  
recordLength =  Length[ outputGl[[1,All]] ]; 
sectionData = {};  usedGP ={}; 
ovScale = OptionValue[vecScale ];
Do[ 
  thisPt = pts[[i]] //N;
  neis = Nearest[outputGl, thisPt, nneis , DistanceFunction -> (myDist[#1, #2] &) ];  (* neis = nearest neighbours *)
            dneis = myDist[thisPt, # ] & /@ neis  ; dneisI =  1/(mindist+dneis)^2   ; dneisIT = Total[dneisI];
  If[ recordLength== 10 , (* CPE  = {ux,uy,epsxx,epsyy,gammaxy, sxx, syy, sxy}   *) 
        rec= Sum[ neis[[iG, 3 ;; 10]] *dneisI[[iG]] , {iG, 1, nneis }   ] / dneisIT       ] ; 
  If[ recordLength == 12, (* CAX =  {ux,uy,epsrr,epstt, epszz,gammarz, srr, stt, szz, srz }   *)
        rec= Sum[ neis[[iG, 3 ;; 12]] *dneisI[[iG]] , {iG, 1, nneis }   ] / dneisIT     ] ;       
  If[ recordLength == 6,  (* CPE..P  seepage:    x,y, wx, wy, pp kkk *)
          rec= Sum[ neis[[iG, 1 ;; 6]] *dneisI[[iG]] , {iG, 1, nneis }   ] / dneisIT ;  
          rec[[1;;2]] = thisPt;       ] ;  
    
  AppendTo[ sectionData , rec  ] ;
  Do[ AppendTo[ usedGP ,  neis[[iG, 1 ;; 2]] ] , {iG, 1,nneis} ] ;
,{i,1,n+1}];

If[ OptionValue[withGP], 
 g0 =  Graphics[ { Green , Point[ outputGl[[All,1;;2]]] , Red, Point[ usedGP  ], Blue, Thick, Line[{from ,to }]  }] , g0={} ];

If[oV, globalAux = sectionData; Print["read sectionData from globalAux" ]] ; 

If[ recordLength== 10 ,    (* plane strain:    x,y,ux,uy,epsxx,epsyy,gammaxy,sigxx,sigyy,sigxy *)
g1 = ListLinePlot[  sectionData[[All,1;;2]] //Transpose, Filling -> Axis, PlotLegends->{"ux","uy"} ,AxesLabel->{ "x/"~StringJoin~ToString[Lxi], "[m]"}] ; 
g2 = ListLinePlot[  sectionData[[All,3;;5]] *100//Transpose, Filling -> Axis, PlotLegends->{ "epsxx","epsyy","gammaxy" } ,AxesLabel->{ "x/"~StringJoin~ToString[Lxi], "[%]"}] ; 
g3 = ListLinePlot[sectionData[[All,6;;8]] //Transpose , Filling -> Axis, PlotLegends->{"sxx","syy", "sxy"} ,AxesLabel->{ "x/"~StringJoin~ToString[Lxi], "[kPa]"}] ; 
]; 

If[ recordLength== 12 , (* axisymmetric:  r,z,     ur,uz,   epsrr,epstt,epszz,gammarz,   sigrr,sigtt,sigzz,sigrz   *)
g1 = ListLinePlot[  sectionData[[All,1;;2]] //Transpose, Filling -> Axis, PlotLegends->{"ur","uz"} ,AxesLabel->{ "x/"~StringJoin~ToString[Lxi], "[m]"}] ; 
g2 = ListLinePlot[  sectionData[[All,3;;6]] *100//Transpose, Filling -> Axis, PlotLegends->{ "epsrr","epstt","epszz", "gammarz" } ,AxesLabel->{ "x/"~StringJoin~ToString[Lxi], "[%]"}] ; 
g3 = ListLinePlot[sectionData[[All,7;;10]] //Transpose , Filling -> Axis, PlotLegends->{"srr","stt", "szz" , "srz"} ,AxesLabel->{ "x/"~StringJoin~ToString[Lxi], "[kPa]"}] ; 
]; 

debug = sectionData; 

If[ recordLength== 6 ,  (* seepage:    x,y, wx, wy, pp kkk*)
 normalCCW = {{0,-1},{1,0}} . Normalize[to - from];  
 ww = Arrow[{#[[1;;2]] , #[[1;;2]] +  ovScale *  #[[3;;4]]}]&  /@ sectionData; 
 g1 = Show[{g0, Graphics[ww] }];
(*
wektorki =  Append[ (  Partition[#,2] & /@ sectionData\[LeftDoubleBracket] All, 1;;4 \[RightDoubleBracket]  ) , {(from + to)/2 + 0.1 Lxi*normalCCW , {0,0} } ]; (* append an offline point for ListvectorPlot *)
g1 =Show[g0, { ListVectorPlot[  wektorki  ,AxesLabel->{ "x/"~StringJoin~ToString[Lxi], "[m/s]"},  VectorPoints  \[Rule] All   ,  VectorScale \[Rule] Large   ]  }]; 
*) 
g2 = ListLinePlot[  sectionData[[All,5]] ,  Filling -> Axis, PlotLegends->{ "total \n waterhead" } ,AxesLabel->{ "x/"~StringJoin~ToString[Lxi], "[m H2O]"}] ; 
 unitTangent = Normalize[to - from];
 normalCCW = {{0,-1},{1,0}} . unitTangent; 
 
 dataTan =  unitTangent . #[[3;;4]] & /@  sectionData[[All, 1;;4]];
 dataNorm = normalCCW . #[[3;;4]] & /@  sectionData[[All, 1;;4]]; 
g3 =  ListLinePlot[ {  dataTan, dataNorm } ,  Filling -> Axis, PlotLegends->{ "Flux along \n  the section",  "Flux normal \n to the section" } ,AxesLabel->{ "x/"~StringJoin~ToString[Lxi], "[m/s]"}] ;  
]; 

{g0, g1,g2, g3}
]


(*  this module contourplots  the column  FieldNumber  over deformed GP and plot the deformed mesh  by user *)
Options[plotPostProcessU] = {xxuu -> {1,2,3,4}, withBC -> False , withMPC -> False , withGP -> False , interpolationOrder -> 0, verbose-> False };
plotPostProcessU[mesh_,Uglobsol_,outputGl_,FieldNumber_, scalingFactor_: 1, OptionsPattern[] ] :=  Module[
{g1,g2,g3, g4, elements, xx, reduNodes,numberOfGraphics,i,deformedxx,deformedxxG,eaux,x,y,ux,uy,OutputField,meshDeformed,
 gDOFs, j, iP, iS,  dataRange, oV, nxx, ip, xxp, ioff, uu, dofs},
 
 oV = OptionValue[verbose]; 
 {x,y,ux,uy} = Transpose[outputGl][[1;;4 ]];
 OutputField= Transpose[outputGl][[FieldNumber]];    (* from Gauss points *)
{elements, xx, reduNodes} = mesh;


deformedxxG={x+scalingFactor*ux,y+scalingFactor*uy} //Transpose ;     (* shifted xxGP *)
If[oV, Print["just calculated deformedxxG " ]]; 

If[ Length[regionUOutskirtNodes] ==0, nxx=0,   nxx =regionUOutskirtNodes[[1,All]] // Length   ];
xxpoly = {}; 
Do[ ip= regionUOutskirtNodes[[1,i]];   
  xxp =xx[[ ip ]]; 
  {dofs, ioff } = nodeGlobalDofsList[[ip]] ;  
  uu = Flatten[Uglobsol][[ioff;;ioff+1]];   
  AppendTo[xxpoly, xxp + scalingFactor* uu  ];   
,{i,1,nxx}]; 

(* xxpoly = (mesh[[2,#]] + scalingFactor*Uglobsol[[#]]  & /@ regionUOutskirtNodes[[1]] );   this works only if one region *)

If[oV, Print["just calculated  xxpoly= ", xxpoly  ]]; 

dataRange = { Min[#], Max[#] } &  /@  Transpose[ xxpoly]; 
If[oV, Print["just calculated  dataRange= ", dataRange  ]];
regionFunction=Function[{x,y,z},Graphics`PolygonUtils`PointWindingNumber[ xxpoly , {x ,y }] =!= 0   ] ;    

If[oV, Print["before  g1" ]];
g1=ListContourPlot[Transpose[{deformedxxG[[All,1]],deformedxxG[[All,2]], OutputField }],
                     ContourLabels ->All, ColorFunction->"DarkRainbow", 
                     (* Evaluate[ wrapped[regionFunction]  ] , *)     
                     RegionFunction -> regionFunction,          
                     AspectRatio->Automatic ,
                     (* DataRange -> dataRange,*)
                      PlotLegends-> Automatic, InterpolationOrder -> interpolationOrder ];
 
nxx =xx // Length   ;
deformedxx = {};  
If[ scalingFactor == 0 , deformedxx = xx];  (* for files imported from fortran (without nodeGlobalDofsList) *)
If[ scalingFactor != 0 ,  
      Do[ {dofs, ioff } = nodeGlobalDofsList[[i]] ;  
     uu = Flatten[Uglobsol][[ioff;;ioff+1]];   
     AppendTo[deformedxx, xx[[i]] + scalingFactor* uu  ];   
    ,{i,1,nxx}]
    ];  
 
meshDeformed = {elements, deformedxx, reduNodes };

 If[oV, Print["before  g2" ]];
 
g2 = showMesh[ meshDeformed , withBC -> OptionValue[withBC], withMPC ->  OptionValue[withMPC]  ] ;

 If[oV, Print["before  g3" ]]; 
  If[ OptionValue[withGP],
       g3 = Graphics[{Green, Point[ deformedxxG ] } ] 
       ,g3={}    ]; 
 If[oV, Print["before  g4" ]];      
  g4 = Graphics[ Point[ xxpoly]]; 
     { g1,g2,g3 ,g4}  
];


Options[plotPostProcessP]  = {scalingFactor -> 1, nContours -> 40, streamLines -> True, verbose -> False, interpolationOrder -> 1, 
contourRegion-> True, flowRegion -> True  };
plotPostProcessP[mesh_,PGlobsol_,outputGl_, OptionsPattern[] ] := Module[
{elements, xx, reduNodes,nel, i,j, deformedxx, xxe,g1,g2,g3,vw1,vw2,vectorPlotList,contourPlotList,pRange,sF,nRedu,xxRedu,x,y,oV ,oIO,oSL,oCR, oFR},
{elements, xx, reduNodes} = mesh;
sF = OptionValue[scalingFactor];
oV = OptionValue[verbose];
oIO = OptionValue[ interpolationOrder];
oSL = OptionValue[ streamLines ];
oCR = OptionValue[  contourRegion ];
oFR = OptionValue[ flowRegion ];

{x,y,vw1,vw2} = Transpose[outputGl[[All,1;;4]]];
nRedu =    Length[reduNodes];   xxRedu = xx;
If[ nRedu > 0,  Do[ xxRedu = Drop[xxRedu, { reduNodes[[i,1]] } ]    (* reduNodes redefined 28.05.2020*)
                   ,  {i,nRedu,1,-1  }];	];
contourPlotList = {xxRedu[[All,1]], xxRedu[[All, 2]], PGlobsol  } //Transpose;
If[oV, Print[" in plotPostProcessP just before g1 " ]];
pRange = MinMax[ contourPlotList[[All,3]] ]; 
g1=ListContourPlot[contourPlotList, AspectRatio  -> Automatic, Contours->OptionValue[nContours], ContourLabels ->True, 
                                   PlotRange -> All, ColorFunctionScaling -> False,  ColorFunction->ColorData[{"Rainbow" ,pRange }],  
                                     RegionFunction ->  oCR,  PlotLegends -> True, 
                                    InterpolationOrder ->   oIO ] ;
If[oV, Print[" in plotPostProcessP just before g2 " ]];
g2=Graphics[{Blue,PointSize[Medium],Point[Table[{x[[i]],y[[i]]},{i,1,Length[x]}]],Darker[Blue],
              Arrowheads[Medium],Table[Arrow[{{x[[i]],y[[i]]},{x[[i]]+sF*vw1[[i]],y[[i]]+sF*vw2[[i]]}}],{i,1,Length[x]}]}];
If[ oSL,
If[oV, Print[" in plotPostProcessP just before g3 , because verbose=True I saved {{x, y, vw1, vw2 }, ... } as globalAux " ];
          globalAux =  Transpose[{x, y, vw1, vw2 }]   ];
g3 = ListStreamPlot[  Partition[#,2]& /@ (Transpose[{x, y, vw1, vw2 }] ),  StreamScale -> None, 
                                 RegionFunction ->  oFR ,  StreamScale -> Full, StreamStyle -> "Arrow" ],
g3={}];
(* If[ sF > 10,  Print[Show[g1,g2, g3] ],  Print[Show[g1,g3]] ] ; *)
Print[" The water velocity arrow is calculated in the middle of the element only.   set maxGredu to 1   GaussInt={maxG ,maxGredu ,maxGRHS};     "];
 { g1,g2,g3 } 
];


End[]
EndPackage[ ];
$Context = "FEM`Plane10G`";


Print[ Style["You are in the context FEM`Plane10G`  that provides: ",Bold]   ,"
         showMesh, showElement, showElementEigenmode              (*manipulations with meshes*)
		     plotPostProcessU, plotPostProcessP, sectionPlot  "
 ];
