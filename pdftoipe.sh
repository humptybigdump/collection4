# !/bin/bash
echo $1

TMPFILE=`mktemp`
TMPFILE="${TMPFILE}.svg"

inkscape --verb=EditSelectAll --verb=ObjectToPath --export-plain-svg=$TMPFILE $1
./svgtoipe.py $TMPFILE $2
#rm $TMPFILE

