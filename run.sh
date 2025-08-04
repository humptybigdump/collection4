#!/bin/bash
#foamVersion="OpenFOAM-dev"

cd ${0%/*} || exit 1
clear

RED='\033[0;31m'
BLUE='\033[0;34m'
BGREEN='\033[1;32m'  
NC='\033[0m'
BLGRAY='\033[1;37m'

source clean.sh

application='icoFoam'

# Source OF run functions
. $WM_PROJECT_DIR/bin/tools/RunFunctions

#------------------------------------------------------------------------------
echo -e "\n
${BLGRAY}Project Info.${NC}
Transient, incompressible, laminar flow passing a circular cylinder."
echo -e "
-------------------------------------------------------------------------------
"

#------------------------------------------------------------------------------
echo -e "\n
${BLUE}Step 1: Create mesh.${NC}"
runApplication blockMesh
echo -e "
-------------------------------------------------------------------------------
"
echo -e "
${BLUE}Step 2: Decompose mesh for parallel calculations.${NC}"
runApplication decomposePar
echo -e "
-------------------------------------------------------------------------------
"

#------------------------------------------------------------------------------
if [ `which $application` ]
then

    #--------------------------------------------------------------------------
    echo -e "${BLUE}Step 3: Simulation start.${NC}"
   
    runParallel $application

else

    #--------------------------------------------------------------------------
    echo -en "   - Can not start simulation,"
    echo -en " '${RED}$application$NC'"
    echo -e " not available"

fi

echo -e "
-------------------------------------------------------------------------------
"

echo -e "${BLUE}Step 4: Reconstruct decomposed case.${NC}"
runApplication reconstructPar
echo -e "\n${BLGRAY}End.${NC}\n"

exit


