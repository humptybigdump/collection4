#!/bin/bash

puzzle=$1

cargo run encode "$puzzle" > clauses.tmp
candy -model clauses.tmp > model.tmp
cargo run decode model.tmp "$puzzle"
