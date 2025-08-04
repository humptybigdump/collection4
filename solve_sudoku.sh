#!/bin/bash

SOLVER="../../../glucose-syrup/parallel/glucose-syrup_static -model"

if [ ! -f interpreter ]; then
    make
fi

# cat $1 | ./encoder | $SOLVER | tee result.txt
cat $1 | ./encoder | $SOLVER > result.txt
cat result.txt | ./interpreter
