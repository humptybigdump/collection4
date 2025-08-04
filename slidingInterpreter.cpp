#include <iostream>
#include <stdlib.h>
#include <stdio.h>
#include <ctype.h>
#include <vector>
#include <sstream> 
typedef std::vector<int> v1d;
typedef std::vector<v1d> v2d;
typedef std::vector<v2d> v3d;
typedef std::vector<v3d> v4d;
typedef std::vector<v4d> v5d;
typedef std::vector<v5d> v6d;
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

    std::string inputPuzzle= argv[1];
    std::vector<std::string> split;
    std::string tmp; 
    std::stringstream check(inputPuzzle);

    while(getline(check, tmp, '-')) {
        split.push_back(tmp);
    } 

    int height = split.size(); 
    int width = split[0].size();
    int domainSize = height * width; 

	int variables = 0;
	std::vector<std::vector<int>> inputRes = loadFormula(argv[2]);

    std::cout << "c Split Input " << height << "x" << width << ":" << std::endl;   
    for (u_int i = 0; i < split.size(); i++) {
        std::cout << "c " <<  split[i] << std::endl;   
    }   



    v6d actions(height+1, v5d(width+1, v4d(domainSize+1, v3d(height+1, v2d(width+1, v1d(domainSize+1, 0))))));
	int counter = width*height*domainSize+1;  
    for (int v1 = 1; v1 <= domainSize - 1; v1++) {
        // top left, not 0
        actions[1][1][v1][1][2][domainSize] = counter; // R
        actions[1][1][v1][2][1][domainSize] = counter + 1; // D 
        // top right, not 0
        actions[1][width][v1][1][width-1][domainSize] = counter + 2; // L
        actions[1][width][v1][2][width][domainSize] = counter + 3; // D
        // bot left, not 0
        actions[height][1][v1][height][2][domainSize] = counter+4 ; // R
        actions[height][1][v1][height-1][1][domainSize] = counter +5; // U
        // bot right, not 0
        actions[height][width][v1][height][width-1][domainSize] = counter + 6; // L
        actions[height][width][v1][height-1][width][domainSize] = counter + 7; // U
        counter += 8;
    }
    // innerborder top,bot  
    for (int col = 2; col <= width - 1; col++) {
        for (int v = 1; v <= domainSize - 1; v++) {
            //top, not 0
            actions[1][col][v][1][col-1][domainSize] = counter; // L 
            actions[1][col][v][1][col+1][domainSize] = counter+1; // R
            actions[1][col][v][2][col][domainSize] = counter+2; // D
            //bot, not 0
            actions[height][col][v][height][col-1][domainSize] = counter+3; // L 
            actions[height][col][v][height][col+1][domainSize] = counter+4; // R
            actions[height][col][v][height-1][col][domainSize] = counter+5; // U
            counter += 6;
        }
    }
    //innerborder left,right
    for (int row = 2; row <= height-1; row++) {
        for (int v = 1; v <= domainSize-1; v++) {
            // left, not 0
            actions[row][1][v][row][2][domainSize] = counter; // R
            actions[row][1][v][row-1][1][domainSize] = counter+1; // U
            actions[row][1][v][row+1][1][domainSize] = counter+2; // D
            // right, not 0
            actions[row][width][v][row][width-1][domainSize] = counter+3; // L
            actions[row][width][v][row-1][width][domainSize] = counter+4; // U
            actions[row][width][v][row+1][width][domainSize] = counter+5; // D
            counter += 6;
        }
    }
    // innerspace 
    for (int row = 2; row <= height-1; row++) {
        for (int col = 2; col <= width-1; col++) {  
            for (int v = 1; v <= domainSize-1; v++) {
                // not 0
                actions[row][col][v][row][col-1][domainSize] = counter; // L 
                actions[row][col][v][row][col+1][domainSize] = counter+1; // R 
                actions[row][col][v][row-1][col][domainSize] = counter+2; // U
                actions[row][col][v][row+1][col][domainSize] = counter+3; // D
                counter += 4; 
            }
        }
    }

    // for (int i = 0; i < inputRes.size(); i++) {
        // for (int j = 0; j < inputRes[0].size(); j++) {
        	// std::cout << inputRes[i][j] << " ";   
        // }
        // std::cout << std::endl; 
    // }


	for (int t = 0; t < inputRes.size(); t++) {
        for (int a = width*height*domainSize+1; a < inputRes[0].size(); a++) {
            // std::cout << inputRes[t][a] << std::endl;
            if (inputRes[t][a] > 0) {
                // std::cout << inputRes[t][a] << std::endl;
                for (int row1 = 1; row1 <= height; row1++) {
                    for (int col1 = 1; col1 <= width; col1++) {
                        for (int v1 = 1; v1 <= domainSize-1; v1++) {
                            for (int row2 = 1; row2 <= height; row2++) {
                                for (int col2 = 1; col2 <= width; col2++) {
                                    if (actions[row1][col1][v1][row2][col2][domainSize] == inputRes[t][a]) {
                                        // std::cout << inputRes[t][a] << std::endl;
                                        // std::cout << row1 << " " << col1 << " " << v1 << std::endl;
                                        // std::cout << row2 << " " << col2 << " " << domainSize << std::endl;
                                        if (row1 < row2) std::cout << "U";
                                        if (row1 > row2) std::cout << "D";
                                        if (col1 < col2) std::cout << "L";
                                        if (col1 > col2) std::cout << "R";
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    std::cout << std::endl;
    return 0;
}
