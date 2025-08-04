#!/bin/bash

puzzle=$@

cargo run encode $puzzle > clauses.tmp \
	&& echo "Clauses generated!" \
	&& ./candy -model clauses.tmp > model.tmp
cargo run decode $puzzle model.tmp


