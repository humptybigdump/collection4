#!/bin/bash
# requires incplan-picosat961 executable in ../incplan/bin/
# takes puzzle as argument and returns actions that lead to solution
./slidingEncoder $1 > slidingEncoding.dimspec.cnf
./../incplan/bin/incplan-picosat961 slidingEncoding.dimspec.cnf > slidingResult.cnf 
./slidingInterpreter $1 slidingResult.cnf