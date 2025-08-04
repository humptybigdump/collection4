extern "C" {
    #include "ipasir.h"
}

#include <iostream>
#include <stdlib.h>
#include <stdio.h>
#include <ctype.h>
#include <vector>

bool ipasir = false;

bool loadSpecs (const char* filename, int* outN) {
    FILE* f = fopen(filename, "r");
	if (f == NULL) return false;
	int c = 0;
    int N = 0;
    c = fgetc(f);
    while (isdigit(c)){ //get N
        N = N*10 + (c-'0');
        c = fgetc(f);
    }
    fclose(f);
	*outN = N;
	return true;
}



bool loadSoduko(const char* filename, int** outSoduko,  int N) {
	FILE* f = fopen(filename, "r");
	if (f == NULL) return false;
	int c = 0;
    c = fgetc(f); // skip N 
    c = fgetc(f); 
    while (!isdigit(c)) c = fgetc(f); // skip anything until first row of soduko
    int rowCounter = 0;
    while (rowCounter < N*N) {
        int colCounter = 0;
        while (colCounter < N*N) {
            int cell = 0;
            if (isdigit(c)) cell = c - '0';
            else return false;
            c = fgetc(f);
            while(isdigit(c)) {
                 cell = cell*10 + (c-'0');
                 c = fgetc(f);
            }
            outSoduko[rowCounter][colCounter] = cell;
            if(isspace(c)) c = fgetc(f);
            else if (rowCounter != N*N - 1) return false;
            colCounter++;
        }
        rowCounter += 1;
    }
    fclose(f);
	return true;
}

void addConstraints (void* solver, int N) {

    /** 
     * TODO: Save iterations by combining the two functions below 
     * */

    if (!ipasir) std::cout << "c At most one value v (1 <= v <= N*N) per row" << std::endl;
    for (int value = 0; value < N*N; value++){
        int value_offset = value * N*N*N*N;     
        for (int row = 0; row < N*N; row++) {
            int row_offset = row * N*N;  
            for (int i = 0; i < N*N; i++) {
                for (int j = i + 1; j < N*N; j++) {
                    int v1 = -1 * (1 + i + value_offset + row_offset);
                    int v2 = -1 * (1 + j + value_offset + row_offset);
                    if(ipasir) ipasir_add(solver, v1);
                    if(ipasir) ipasir_add(solver, v2);
                    if(ipasir) ipasir_add(solver, 0);
                    if (!ipasir) std::cout << v1 << " " << v2 << " 0" << std::endl;
                }
            }
        }
    }

    if (!ipasir) std::cout << "c At least one value v (1 <= v <= N*N) per row" << std::endl;
    for (int value = 0; value < N*N; value++) {
        int value_offset = value * N*N*N*N;
        for (int row = 0; row < N*N; row++) {
            int row_offset = row * N*N; 
            for (int col = 1; col <= N*N; col++) {
                int v = col + row_offset + value_offset;
                if(ipasir) ipasir_add(solver, col + row_offset + value_offset);
                if (!ipasir) std::cout << v << " ";
            }
            if(ipasir) ipasir_add(solver, 0);
            if (!ipasir) std::cout << "0" << std::endl;
        }
    }

    if (!ipasir) std::cout << "c At most one value v (1 <= v <= N*N) per col" << std::endl;
    for (int value = 0; value < N*N; value++){
        int value_offset = value * N*N*N*N;
        for (int col_offset = 0; col_offset < N*N; col_offset++) {
            for (int i = 0; i < N*N; i++) {
                int local_offset1 = i * N*N;
                for (int j = i + 1; j < N*N; j++) {
                    int local_offset2 = j * N*N; 
                    int v1 = -1 * (1 + local_offset1 + value_offset + col_offset);
                    int v2 = -1 * (1 + local_offset2 + value_offset + col_offset);
                    if(ipasir) ipasir_add(solver, v1);
                    if(ipasir) ipasir_add(solver, v2);
                    if(ipasir) ipasir_add(solver, 0);
                    if (!ipasir) std::cout << v1 << " " << v2 << " 0" << std::endl;
                }
            }
        }
    }

    if (!ipasir) std::cout << "c At least one value v (1 <= v <= N*N) per col" << std::endl;
    for (int value = 0; value < N*N; value++) {
        int value_offset = value * N*N*N*N;
        for (int col_offset = 1; col_offset <= N*N; col_offset++) {
            for (int row = 0; row < N*N; row++) {
                int row_offset = row * N*N; 
                int v = col_offset + value_offset + row_offset;
                if(ipasir) ipasir_add(solver, v);
                if (!ipasir) std::cout << v << " ";
            }
            if(ipasir) ipasir_add(solver, 0);
            if (!ipasir) std::cout << "0" << std::endl;
        }
    }

    if (!ipasir) std::cout << "c At most one value v (1 <= v <= N*N) per box" << std::endl;
    for (int value = 0; value < N*N; value++) {
        int value_offset = value * N*N*N*N; 
        for (int box_row = 0; box_row < N; box_row++) {
            int box_row_offset = box_row * N*N*N; 
            for (int box_col = 0; box_col < N; box_col++) {
                int box_col_offset = box_col * N; 
                for (int i = 0; i < N*N; i++) {
                    int col_offset1 = i % N;
                    int row_offset1 = i / N;
                    for (int j = i + 1; j < N*N; j++) {
                        int col_offset2 = j % N;
                        int row_offset2 = j / N;
                        int v1 = -1 * (1 + col_offset1 + row_offset1*N*N + value_offset + box_col_offset + box_row_offset);
                        int v2 = -1 * (1 + col_offset2 + row_offset2*N*N + value_offset + box_col_offset + box_row_offset);
                        if(ipasir) ipasir_add(solver, v1);
                        if(ipasir) ipasir_add(solver, v2);
                        if(ipasir) ipasir_add(solver, 0);
                        if (!ipasir) std::cout << v1 << " " << v2 << " 0" << std::endl;
                    }
                }
            }

        }
    }

    if (!ipasir) std::cout << "c At least one value v (1 <= v <= N*N) per box" << std::endl;
    for (int value = 0; value < N*N; value++) {
        int value_offset = value * N*N*N*N; 
        for (int box_row = 0; box_row < N; box_row++) {
            int box_row_offset = box_row * N*N*N; 
            for (int box_col = 0; box_col < N; box_col++) {
                int box_col_offset = box_col * N; 
                for (int i = 0; i < N*N; i++) {
                int col_offset1 = i % N;
                int row_offset1 = i / N;
                int v = 1 + col_offset1 + row_offset1 * N*N + value_offset + box_col_offset + box_row_offset;
                if(ipasir) ipasir_add(solver, v);
                if (!ipasir) std::cout << v << " ";
                }
            if(ipasir) ipasir_add(solver, 0);
            if (!ipasir) std::cout << " 0" << std::endl;
            }
        }
    }

    if (!ipasir) std::cout << "c At most one value v (1 <= v <= N*N) per cell" << std::endl;
    for (int row = 0; row < N*N; row++) {
        int row_offset = row * N*N;     
        for (int col_offset = 1; col_offset <= N*N; col_offset++) {
            for (int i = 0; i < N*N; i++) {
                for (int j = i+1; j < N*N; j++) {
                    int v1 = -1 * (col_offset + row_offset + i * N*N*N*N);
                    int v2 = -1 * (col_offset + row_offset + j * N*N*N*N);
                    if(ipasir) ipasir_add(solver, v1);
                    if(ipasir) ipasir_add(solver, v2);
                    if(ipasir) ipasir_add(solver, 0);
                    if (!ipasir) std::cout << v1 << " " << v2 << " 0" << std::endl;
                }
            }
        }   
    }

    if (!ipasir) std::cout << "c At least one value v (1 <= v <= N*N) per cell" << std::endl;
    for (int row = 0; row < N*N; row++) {
        int row_offset = row * N*N;     
        for (int col_offset = 1; col_offset <= N*N; col_offset++) {
            for (int value = 0; value < N*N; value++) {
                int v = col_offset + row_offset + value * N*N*N*N;
                if(ipasir) ipasir_add(solver, v);
                if (!ipasir) std::cout << v << " ";    
            }
            if(ipasir) ipasir_add(solver, 0);
            if (!ipasir) std::cout << "0" << std::endl;
        }
    }       
}

void initClauses (void* solver, int** soduko, int N) {
    if(!ipasir) std::cout << "c Add constraint for initial variable assignment" << std::endl;
    for (int row = 0; row < N*N; row++) {
        for (int col = 0; col < N*N; col++) {
            int entry = soduko[row][col];
            if (entry != 0) {
                int row_offset = row * N*N; 
                int var = row_offset + col + 1 + (soduko[row][col] - 1) * N*N*N*N;
                if(ipasir) ipasir_add(solver, var);
                if(ipasir) ipasir_add(solver, 0);
                if(!ipasir) std::cout << var << " 0" << std::endl;
            }
        }
    }
}


int main(int argc, char **argv) {
	if(ipasir) std::cout << "c Using the incremental SAT solver " << ipasir_signature() << std::endl;

	if (argc != 2  && argc != 3) {
		puts("c USAGE: ./example <Soduko>");
		return 0;
	}

    // check with or without ipasir -- default is false 
    if (argc == 3){
        if (atoi(argv[2]) == 1) ipasir = true;
        else ipasir = false;
    }

    int N = 0;
	bool loadedspecs = loadSpecs(argv[1], &N);
    if (!loadedspecs) std::cout << "(loadedspecs: unable to process input file " << std::endl; 

    int **soduko = new int* [N*N];
    for (int i = 0; i < N*N; i++) soduko[i] = new int [N*N];
    bool loadedsoduko = loadSoduko(argv[1], soduko, N);
    if (!loadedsoduko) std::cout << "loadedsoduko: unable to process input file" << std::endl; 

    // print input soduko 
    // std::cout << N << std::endl;
    // for (int i = 0; i < N*N; i++) {
    //     for (int j = 0; j < N*N; j++) std::cout << soduko[i][j] << " ";
    //     std::cout << std::endl;
    // }

    void *solver = ipasir_init();

    addConstraints(solver, N);
    initClauses(solver, soduko, N);

    if(ipasir) {
        int satRes = ipasir_solve(solver);

        if (satRes == 10) std::cout << "c SATISFIABLE" << std::endl;
        else std::cout << "c UNSATISFIABLE" << std::endl;

        // output formatting 
        int solvedSoduko[N*N][N*N];
        for (int var = 1; var <= N*N*N*N*N*N; var++) {
            int value = ipasir_val(solver, var);
            if (value > 0) {
                int assignment = (var - 1) / (N*N*N*N) + 1;
                int value_offset = (assignment - 1) * N*N*N*N;
                int row = (var - 1 - value_offset) / (N*N) ;
                int col = (var - 1) % (N*N); 
                solvedSoduko[row][col] = assignment; 
            }
        }
        std::cout << "SOLUTION:" << std::endl;
        std::cout << N << std::endl;
        for (int i = 0; i < N*N; i++) {
            for (int j = 0; j < N*N; j++) std::cout << solvedSoduko[i][j] << " ";
            std::cout << std::endl;
        }
    }

    //deallocate
    for (int i = 0; i < N*N; i++) delete [] soduko[i];
    delete [] soduko;

	return 0;
}
