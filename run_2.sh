#!/bin/bash

cargo run encode $1 | tee clauses.tmp | ./incplan - | tee model.tmp
cargo run decode model.tmp $1
