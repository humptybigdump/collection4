
#include <iostream>
#include <stdlib.h>
#include <stdio.h>
#include <ctype.h>
#include <vector>
#include <sstream> 
#include <string.h> 
#include <tuple>
#include <cstdio>
#include <memory>
#include <stdexcept>
#include <array>

using namespace std;

int width;
int height; 
vector<vector<vector<int>>> variables;
vector<int> solution; 
int varcounter; 
static int amountColors = 2;

void loadPuzzle (char* in) {
    std::string input = in;
    std::string tmp; 
    std::stringstream check(input);
    getline(check, tmp, ','); 
    width = atoi(tmp.c_str());
    getline(check, tmp, ':');
    height = atoi(tmp.c_str());
}

/**
 * Reads a formula from a given file 
 */
bool loadFormula(const char* filename) {
	FILE* f = fopen(filename, "r");
    std::vector<std::vector<int>> out; 
	int maxVar = 0;
	int c = 0;
    
	bool neg = false;	
    bool solved = false;
    int counter = 0; 
    std::vector<int> tmp; 

    while (c != 'v') c = fgetc(f);
    while (c != EOF) {
        c = fgetc(f); 
        // negative number coming
        if (c == '-') {
			neg = true;
			continue;
		}
        // number
		if (isdigit(c)) {
			int num = c - '0';
			c = fgetc(f);
			while (isdigit(c)) {
				num = num*10 + (c-'0');
				c = fgetc(f);
			}
			if (neg) {
				num *= -1;
			}
			neg = false;
            solution.push_back(num);
            solved = true;
		}
    }
	fclose(f);
	return solved;
}

/**
 * variables[row][col][color], 
 * row = 0 to height-1 
 * col = 0 to width-1
 * color = 0, if field white
 *         1, if field black 
 * */
void init_fieldvars() {
    for (int i = 0; i < height; i++) {
        std::vector<std::vector<int>> tmp2d;
        for (int j = 0; j < width; j++) {
            std::vector<int> tmp1d;
            for (int k = 0; k < amountColors; k++) {
                tmp1d.push_back(varcounter);
                varcounter++;
            }
            tmp2d.push_back(tmp1d);
        }
        variables.push_back(tmp2d);
    }
}

void printSol() {
    for (int row = 0; row < height; row++) {
        for (int col = 0; col < width; col++) {
            for (int i = 0; i < solution.size(); i++) {
                if (solution[i] == variables[row][col][0]) {
                    cout << "0";
                    break; 
                }
                if (solution[i] == variables[row][col][1]) {
                    cout << "1";
                    break;
                }
            }
        }
        cout << ";";
    }
    cout << endl;
}


int main(int argc, char** argv) {
    // printf("c This is Tobias Hombuecher's hidoku interpreter\n");
    // printf("c USAGE: ./hidokuInterp <hidoku: width,height: , , ; ...; ...> <sat-solver-out.cnf>\n");

    if (argc != 3) {
        printf("(Decoder) ERROR: wrong amount of arguments\n");
        return 1;
    }
    varcounter = 1; 
    loadPuzzle(argv[1]);
    bool solved = loadFormula(argv[2]);

    if (solved) {
        init_fieldvars(); 
        printSol();
    } else printf("sol:UNSAT\n");    
}
