#!/bin/bash
# requires incplan-picosat961 executable in ../incplan/bin/
# takes puzzle as argument and returns actions that lead to solution
./sokobanEncoder $1 > sokobanEncoding.dimspec.cnf
./../incplan/bin/incplan-picosat961 sokobanEncoding.dimspec.cnf > sokobanResult.cnf 
./sokobanInterpreter $1 sokobanResult.cnf