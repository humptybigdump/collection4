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
#include <fstream>
typedef std::vector<int> v1d;
typedef std::vector<v1d> v2d;
typedef std::vector<v2d> v3d;
typedef std::vector<v3d> v4d;
typedef std::vector<v4d> v5d;
typedef std::vector<v5d> v6d;



/**
 * Reads a formula from a given file 
 */
std::vector<std::string> loadPuzzle(const char* filename) {
    std::vector<std::string> inputPuzzle;
	std::fstream file;
    file.open(filename,std::ios::in);
    if (file.is_open()){
        std::string line;
        while (getline(file,line)){
            inputPuzzle.push_back(line);
        }
    }
    file.close();
    return inputPuzzle;
}

/**
 * Reads a formula from a given file 
 */
std::vector<std::vector<int>> loadFormula(const char* filename) {
	FILE* f = fopen(filename, "r");
    std::vector<std::vector<int>> out; 
	int maxVar = 0;
	int c = 0;
    
	bool neg = false;	
    int counter = 0; 
    std::vector<int> tmp; 
	while (c != EOF) {
		c = fgetc(f);

		if (c == 'c' || c == 'p' || c == 's') { // skip comments and header
			while(c != '\n') c = fgetc(f);
			continue;
		}
        if (c == '\n') {
            // std::cout << " test" << std::endl;
            // for (int i = 0; i < tmp.size();i++) {
            //     std::cout << tmp[i] << " ";
            // }
            // std::cout << std::endl;
            out.push_back(tmp);
            tmp.clear();
        }
		if (isspace(c)) continue; // skip whitespace
		
		if (c == '-') { // negative number coming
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

			if (abs(num) > maxVar) {
				maxVar = abs(num);
			}
			// add to the solver
            // std::cout << " test " << std::endl;
            tmp.push_back(num);
		}
	}

	fclose(f);
	return out;
}


int main(int argc, char **argv) {

	if (argc != 3 || argv[1] == NULL || argv[2] == NULL) {
		puts("c USAGE: ./slidingOut <PUZZLE> <solution.cnf>");
		return 0;
	}

    std::vector<std::string> inputPuzzle= loadPuzzle(argv[1]);
	std::vector<std::vector<int>> inputRes = loadFormula(argv[2]);

    int height = inputPuzzle.size(); 
    int width = 0; 
    int domainSize = 3; // Worker, Box, Empty 
    //print inputPuzzle sokoban puzzle 

    for (int i = 0; i < inputPuzzle.size(); i++) {
        // std::cout << "c " << inputPuzzle[i] << std::endl;
        if (inputPuzzle[i].size() > width) width = inputPuzzle[i].size();
    }
    // std::cout << height << " x " << width << std::endl;

    // v = 0 -> player
    // v = 1 -> box 
    // v = 2 -> empty 
    v3d states (height, v2d(width, v1d(domainSize, 0)));
    v3d states_ (height, v2d(width, v1d(domainSize, 0)));

    //init state variables 
    int var_counter = 1; 
    bool start = false; 
    for (int row = 0; row < height; row++) {
        for (int col = 0; col < inputPuzzle[row].size(); col++) {
            if (inputPuzzle[row].at(col) == '#' && !start) {
                start = true; 
                continue;
            }
            if (inputPuzzle[row].at(col) != '#' && start) {
                for (int v = 0; v < domainSize; v++) {
                    states[row][col][v] = var_counter;
                    var_counter++;
                }
            }
        }
        start = false;
    }
    int validFields = (var_counter - 1) / domainSize;

    // init actions 
    // at most 4 move actions per reachable field: L,R,U,D
    // requires 1 non-wall field in respective direction
    // at most 4 push actions per reachable field: L,R,U,D 
    // requires 2 non-wall fields in respective direction
    v2d moveL (height, v1d(width, 0)); 
    v2d moveR (height, v1d(width, 0));
    v2d moveU (height, v1d(width, 0));
    v2d moveD (height, v1d(width, 0));
    v2d pushL (height, v1d(width, 0));
    v2d pushR (height, v1d(width, 0));
    v2d pushU (height, v1d(width, 0));
    v2d pushD (height, v1d(width, 0));   
    int actionStart = var_counter; 
    start = false;
    for (int row = 0; row < height; row++){
        for (int col = 0; col < inputPuzzle[row].size(); col++) {
            if (inputPuzzle[row].at(col) == '#' && !start){
                start = true; 
                continue;
            }
            if (inputPuzzle[row].at(col) != '#' && start) {
                // L 
                if (col > 1 && inputPuzzle[row].at(col-1) != '#' ) {
                    moveL[row][col] = var_counter;
                    var_counter++;
                    if (col > 2 && inputPuzzle[row].at(col-2) != '#' ) {
                        pushL[row][col] = var_counter; 
                        var_counter++;
                    }
                }
                // R
                if (col < inputPuzzle[row].size()-2 && inputPuzzle[row].at(col+1) != '#') {
                    moveR[row][col] = var_counter;
                    var_counter++;
                    if (col < inputPuzzle[row].size()-3 && inputPuzzle[row].at(col+2) != '#') {
                        pushR[row][col] = var_counter; 
                        var_counter++;
                    }
                }
                // U
                if (row > 1 && col < inputPuzzle[row-1].size() && inputPuzzle[row-1].at(col) != '#') {
                    moveU[row][col] = var_counter;
                    var_counter++;
                    if (row > 2 && col < inputPuzzle[row-2].size() && inputPuzzle[row-2].at(col) != '#') {
                        pushU[row][col] = var_counter; 
                        var_counter++;
                    }
                }
                // D
                if (row < height-2 && inputPuzzle[row+1].at(col) != '#') {
                    moveD[row][col] = var_counter;
                    var_counter++;
                    if (row < height-3 && inputPuzzle[row+2].at(col) != '#') {
                        pushD[row][col] = var_counter; 
                        var_counter++;
                    }
                }
            }
        }
    }

    for (int row = 0; row < inputPuzzle.size(); row++) {
        for (int col = 0; col < inputPuzzle[row].size(); col++) {
            std::cout << inputPuzzle[row].at(col);
        }
        std::cout << std::endl;
    }

    for (int t = 0; t < inputRes.size(); t++) {
        for (int a = actionStart; a < inputRes[t].size(); a++) {
            if (inputRes[t][a] > 0) {
                for (int row = 0; row < height; row++) {
                    for (int col = 0; col < width; col++) {
                        if (inputRes[t][a] == moveL[row][col]) std::cout << "l";
                        if (inputRes[t][a] == moveR[row][col]) std::cout << "r";
                        if (inputRes[t][a] == moveU[row][col]) std::cout << "u";
                        if (inputRes[t][a] == moveD[row][col]) std::cout << "d";
                        if (inputRes[t][a] == pushL[row][col]) std::cout << "L";
                        if (inputRes[t][a] == pushR[row][col]) std::cout << "R";
                        if (inputRes[t][a] == pushU[row][col]) std::cout << "U";
                        if (inputRes[t][a] == pushD[row][col]) std::cout << "D";
                    }
                }
            }
        }
    }
    std::cout << std::endl;
    return 0;
}
