extern "C" {
    #include "ipasir.h"
}

#include <iostream>
#include <stdlib.h>
#include <stdio.h>
#include <ctype.h>
#include <vector>
#include <chrono>
#include <cmath>  

void initClauses (void* solver, int N) {
	
	// every variable needs a color 
	for (int i = 1; i <= N; i++) {
		ipasir_add(solver, i);
		ipasir_add(solver, -1 * i);
		ipasir_add(solver, 0);
	}

	//add clauses for all triples
	for (int i = 1; i <= std::sqrt(N/2) ; i ++) {
		for (int j = i + 1; j <= std::sqrt(N/2); j++) {
			int a = 2 * i * j;
			int b = i*i - j*j;
			int c = i*i + j*j;
			ipasir_add(solver, a);
			ipasir_add(solver, b);
			ipasir_add(solver, c);
			ipasir_add(solver, 0);
			ipasir_add(solver, -1 * a);
			ipasir_add(solver, -1 * b);
			ipasir_add(solver, -1 * c);
			ipasir_add(solver, 0);
		}
	}


}

int main(int argc, char **argv) {
	std::cout << "c Using the incremental SAT solver " << ipasir_signature() << std::endl;

	if (argc != 2) {
		puts("c USAGE: ./example <size of n>");
		return 0;
	}
	
	int n = atoi(argv[1]);

	void *solver = ipasir_init();
	initClauses(solver, n);
	
	int satRes = 20;
	satRes = ipasir_solve(solver);

	std::cout << "c n:" << n << std::endl;
	if(satRes == 10) {
		std::cout << "c SATISFIABLE" << std::endl;
		std::cout << "v ";
		for (int i = 1; i <= n; i++) std::cout << ipasir_val(solver, i) << " ";
		std::cout << std::endl;
	} else std::cout << "c UNSATISFIABLE" << std::endl;

	return 0;
}