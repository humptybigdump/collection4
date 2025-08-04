#!/bin/bash

g++ encoder.cpp -o encoder

rm coloring_results.txt

echo "1 0" | tee -a coloring_results.txt
echo "1 2 0" | tee -a coloring_results.txt
echo "1 2 3 0" | tee -a coloring_results.txt
echo "1 2 3 4 0" | tee -a coloring_results.txt

for i in $(seq 5 1000); do
    ./encoder $i | ../../glucose-syrup/parallel/glucose-syrup_static -model \
        | grep -e "^v " | cut -c 3- | tee -a coloring_results.txt
done
