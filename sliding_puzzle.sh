#!/bin/bash

if [ "$#" -ne 1 ]; then
	echo "Wrong number of arguments. Syntax: $0 xxxx-xxxx-xxxx-xxxx"
	exit 1
fi

if [ ! -f interpreter ]; then
	make
fi

DimspecSolver=../../ipasir/app/incplan/incplan

./generator "$@" > problem.txt
# ./generator "$@" | tee problem.txt

# $DimspecSolver problem.txt > result.txt
$DimspecSolver problem.txt | tee result.txt

cat result.txt | ./interpreter "$@"

rm problem.txt result.txt
