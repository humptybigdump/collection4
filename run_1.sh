#!/bin/bash

if [ $1 == 'clean' ]; then
	rm clauses.tmp model.tmp var_map.tmp
	exit 0
fi

#puzzle=$(cat $1)
puzzle=$1

cargo run --release encode "$puzzle" > clauses.tmp
candy -model clauses.tmp | tee model.tmp | grep "^c.*" >&2
cargo run --release decode model.tmp "$puzzle"
