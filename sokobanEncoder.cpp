#include <iostream>
#include <stdlib.h>
#include <stdio.h>
#include <ctype.h>
#include <vector>
#include <string.h> 
#include <sstream> 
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

int binomialCoeff(int n, int k) 
{ 
    int C[k+1]; 
    memset(C, 0, sizeof(C)); 
  
    C[0] = 1;  // nC0 is 1 
  
    for (int i = 1; i <= n; i++) 
    { 
        // Compute next row of pascal triangle using 
        // the previous row 
        for (int j = std::min(i, k); j > 0; j--) 
            C[j] = C[j] + C[j-1]; 
    } 
    return C[k]; 
} 

std::vector<std::string> split(const std::string& s, char delimiter) {
   std::vector<std::string> tokens;
   std::string token;
   std::istringstream tokenStream(s);
   while (std::getline(tokenStream, token, delimiter))
   {
      tokens.push_back(token);
   }
   return tokens;
}


/**
 * Reads a formula from a given file 
 */
std::vector<std::string> loadFormula(const char* filename) {
    std::vector<std::string> input;
	std::fstream file;
    file.open(filename,std::ios::in);
    if (file.is_open()){
        std::string line;
        while (getline(file,line)){
            input.push_back(line);
        }
    }
    file.close();
    return input;
}

void initState(int vars, int validFields, std::vector<std::string> input, v3d states) {
    std::cout << "i cnf " << vars << " " << validFields << std::endl;
    bool start = false; 
    for (int row = 0; row < input.size(); row++) {
        for (int col = 0; col < input[row].size(); col++) {
            if (input[row].at(col) == '#' && !start) {
                start = true;
                continue; 
            }
            if (start) {
                switch (input[row].at(col))
                {
                case '#': // wall -> ignore 
                    break;                                          
                case '@': // player
                    // std::cout << "@" << std::endl;
                    std::cout << states[row][col][0] << " " << 0 << std::endl;
                    break;                          
                case '+': // player on goal
                    // std::cout << "+" << std::endl;
                    std::cout << states[row][col][0] << " " << 0 << std::endl;
                    break;                          
                case '$': // box 
                    // std::cout << "$" << std::endl;
                    std::cout << states[row][col][1] << " " << 0 << std::endl;
                    break;                         
                case '*': // box on goal
                    // std::cout << "*" << std::endl;
                    std::cout << states[row][col][1] << " " << 0 << std::endl;
                    break;              
                case '.': // goal
                    // std::cout << "." << std::endl;
                    std::cout << states[row][col][2] << " " << 0 << std::endl;
                    break;                   
                case ' ': // empty
                    // std::cout << " " << std::endl;
                    std::cout << states[row][col][2] << " " << 0 << std::endl;
                    break;                                                                                      
                default:
                    break;
                }
            }
        }
        start = false;
    }
}

void goalState (int vars, int goal_counter, std::vector<std::string> input, v3d states) {
    std::cout << "g cnf " << vars << " " << goal_counter << std::endl;
    for (int row = 0; row < input.size(); row++) {
        for (int col = 0; col < input[row].size(); col++) {
            switch (input[row].at(col))
            {
            case '#': // wall -> ignore 
                break;                                          
            case '@': // player -> ignore 
                break;                          
            case '+': // player on goal
                std::cout << states[row][col][1] << " " << 0 << std::endl;
                break;                          
            case '$': // box -> ignore 
                break;                         
            case '*': // box on goal
                std::cout << states[row][col][1] << " " << 0 << std::endl;
                break;              
            case '.': // goal
                std::cout << states[row][col][1] << " " << 0 << std::endl;
                break;                   
            case ' ': // empty -> ignore 
                break;                                                                                      
            default:
                break;
            }
        }
    }
}

void universalConst (int height, int width, int domainSize, int validFields, int move_counter, int push_counter, int vars,
                     v3d states, int actionsStart, int actionsStop, 
                     v2d moveL, v2d moveR, v2d moveU, v2d moveD, 
                     v2d pushL, v2d pushR, v2d pushU, v2d pushD) {
    int clauses = (validFields
                  + validFields * binomialCoeff(domainSize, 2)
                  + move_counter * 2 + push_counter * 3
                  + binomialCoeff(actionsStop-actionsStart, 2));
    std::cout << "u cnf " << vars << " " << clauses << std::endl;

    for (int row = 0; row < height; row ++) {
        for (int col = 0; col < width; col++) {
            // // each field at least worker, box, empty  
            if (states[row][col][0] != 0) {
                for (int v = 0; v < domainSize; v++) {
                    std::cout << states[row][col][v] << " ";
                }
                std::cout << 0 << std::endl;
            }
            // each field at most worker, box, empty 
            if (states[row][col][0] != 0){
                for (int v1 = 0; v1 < domainSize; v1++) {
                    for (int v2 = v1+1; v2 < domainSize; v2++) {
                        std::cout << (-1)*states[row][col][v1] << " " << (-1)*states[row][col][v2] << " " << 0 << std::endl;
                    }
                }        
            }
            // actions precons 
            // move x -> y, player at x, free at y 
            if (col > 0 && moveL[row][col] != 0) {
                std::cout << (-1)*moveL[row][col] << " " << states[row][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*moveL[row][col] << " " << states[row][col-1][2] << " " << 0 << std::endl;
            }
            if (col < width-1 && moveR[row][col] != 0) {
                std::cout << (-1)*moveR[row][col] << " " << states[row][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*moveR[row][col] << " " << states[row][col+1][2] << " " << 0 << std::endl;
            }
            if (row > 0 && moveU[row][col] != 0) {
                std::cout << (-1)*moveU[row][col] << " " << states[row][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*moveU[row][col] << " " << states[row-1][col][2] << " " << 0 << std::endl;               
            }
            if (row < height-1 && moveD[row][col] != 0) {
                std::cout << (-1)*moveD[row][col] << " " << states[row][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*moveD[row][col] << " "  << states[row+1][col][2] << " " << 0 << std::endl;              
            }
                
            // push x -> y -> z, player at x, box at y, free at z
            if (col > 1 && pushL[row][col] != 0) {
                std::cout << (-1)*pushL[row][col] << " " << states[row][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*pushL[row][col] << " " << states[row][col-1][1] << " " << 0 << std::endl;
                std::cout << (-1)*pushL[row][col] << " " << states[row][col-2][2] << " " << 0 << std::endl;
            }
            if (col < width-2 && pushR[row][col] != 0) {
                std::cout << (-1)*pushR[row][col] << " " << states[row][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*pushR[row][col] << " " << states[row][col+1][1] << " " << 0 << std::endl;
                std::cout << (-1)*pushR[row][col] << " " << states[row][col+2][2] << " " << 0 << std::endl;
            }
            if (row > 1 && pushU[row][col] != 0) {
                std::cout << (-1)*pushU[row][col] << " " << states[row][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*pushU[row][col] << " " << states[row-1][col][1] << " " << 0 << std::endl;
                std::cout << (-1)*pushU[row][col] << " " << states[row-2][col][2] << " " << 0 << std::endl;
            }   
            if (row < height-2 && pushD[row][col] != 0) {
                std::cout << (-1)*pushD[row][col] << " " << states[row][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*pushD[row][col] << " " << states[row+1][col][1] << " " << 0 << std::endl;
                std::cout << (-1)*pushD[row][col] << " " << states[row+2][col][2] << " " << 0 << std::endl;
            }            
        }
    }    

    for (int a1 = actionsStart; a1 < actionsStop; a1++) {
        for (int a2 = a1+1; a2 < actionsStop; a2++) {
            std::cout << (-1)*a1 << " " << (-1)*a2 << " " << 0 << std::endl; 
        }
    }
}

void transitionConst (int height, int width, int domainSize, int vars, int validFields, int move_counter, int push_counter,
                     v3d states, v3d states_,
                     v2d moveL, v2d moveR, v2d moveU, v2d moveD, 
                     v2d pushL, v2d pushR, v2d pushU, v2d pushD) {
    int clauses = move_counter * 2 + push_counter * 3 + validFields * domainSize;
    std::cout << "t cnf " << 2*vars << " " << clauses <<  std::endl;
    // action effects                          
    for (int row = 0; row < height; row ++) {
        for (int col = 0; col < width; col++) {
            // actions effects
            // move x -> y, player at y, free at x 
            if (col > 0 && moveL[row][col] != 0) {
                std::cout << (-1)*moveL[row][col] << " " << states_[row][col][2] << " " << 0 << std::endl;
                std::cout << (-1)*moveL[row][col] << " " << states_[row][col-1][0] << " " << 0 << std::endl;
            }
            if (col < width-1 && moveR[row][col] != 0) {
                std::cout << (-1)*moveR[row][col] << " " << states_[row][col][2] << " " << 0 << std::endl;
                std::cout << (-1)*moveR[row][col] << " " << states_[row][col+1][0] << " " << 0 << std::endl;
            }
            if (row > 0 && moveU[row][col] != 0) {
                std::cout << (-1)*moveU[row][col] << " " << states_[row][col][2] << " " << 0 << std::endl;
                std::cout << (-1)*moveU[row][col] << " " << states_[row-1][col][0] << " " << 0 << std::endl;
            }
            if (row < height-1 && moveD[row][col] != 0) {
                std::cout << (-1)*moveD[row][col] << " " << states_[row][col][2] << " " << 0 << std::endl;
                std::cout << (-1)*moveD[row][col] << " " << states_[row+1][col][0] << " " << 0 << std::endl;
            }
            // push x -> y -> z, free at x, player at y, box at z
            if (col > 1 && pushL[row][col] != 0) {
                std::cout << (-1)*pushL[row][col] << " " << states_[row][col][2] << " " << 0 << std::endl;
                std::cout << (-1)*pushL[row][col] << " " << states_[row][col-1][0] << " " << 0 << std::endl;
                std::cout << (-1)*pushL[row][col] << " " << states_[row][col-2][1] << " " << 0 << std::endl;
            }
            if (col < width-2 && pushR[row][col] != 0) {
                std::cout << (-1)*pushR[row][col] << " " << states_[row][col][2] << " " << 0 << std::endl;
                std::cout << (-1)*pushR[row][col] << " " << states_[row][col+1][0] << " " << 0 << std::endl;
                std::cout << (-1)*pushR[row][col] << " " << states_[row][col+2][1] << " " << 0 << std::endl;
            }
            if (row > 1 && pushU[row][col] != 0) {
                std::cout << (-1)*pushU[row][col] << " " << states_[row][col][2] << " " << 0 << std::endl;
                std::cout << (-1)*pushU[row][col] << " " << states_[row-1][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*pushU[row][col] << " " << states_[row-2][col][1] << " " << 0 << std::endl;
            }
            if (row < height-2 && pushD[row][col] != 0) {
                std::cout << (-1)*pushD[row][col] << " " << states_[row][col][2] << " " << 0 << std::endl;
                std::cout << (-1)*pushD[row][col] << " " << states_[row+1][col][0] << " " << 0 << std::endl;
                std::cout << (-1)*pushD[row][col] << " " << states_[row+2][col][1] << " " << 0 << std::endl;
            }

            // three possibilities per field 
            // field now has player 
            // options: 
            // player was on field before 
            // player got on field by move 
            // player got on field by push
            if (states_[row][col][0] != 0) {
                std::cout << (-1)*states_[row][col][0] << " " << states[row][col][0] << " ";
                if (col < width-1 && moveL[row][col+1] != 0) std::cout << moveL[row][col+1] << " "; 
                if (col > 0 && moveR[row][col-1] != 0) std::cout << moveR[row][col-1] << " "; 
                if (row > 0 && moveU[row+1][col] != 0) std::cout << moveU[row+1][col] << " "; 
                if (row < height-1 && moveD[row-1][col] != 0) std::cout << moveD[row-1][col] << " "; 

                if (col < width-1 && pushL[row][col+1] != 0) std::cout << pushL[row][col+1] << " "; 
                if (col > 0 && pushR[row][col-1] != 0) std::cout << pushR[row][col-1] << " "; 
                if (row < height-1 && pushU[row+1][col] != 0) std::cout << pushU[row+1][col] << " "; 
                if (row > 0 && pushD[row-1][col] != 0) std::cout << pushD[row-1][col] << " "; 
                std::cout << 0 << std::endl;
            }
            // field now has box 
            // options: 
            // box was on field before 
            // box got on field by push 
            if(states_[row][col][1] != 0) {
                std::cout << (-1)*states_[row][col][1] << " " << states[row][col][1] << " "; 
                if (col < width-2 && pushL[row][col+2] != 0) std::cout << pushL[row][col+2] << " "; 
                if (col > 1 && pushR[row][col-2] != 0) std::cout << pushR[row][col-2] << " "; 
                if (row < height-2 && pushU[row+2][col] != 0) std::cout << pushU[row+2][col] << " "; 
                if (row > 1 && pushD[row-2][col] != 0) std::cout << pushD[row-2][col] << " "; 
                std::cout << 0 << std::endl;
            }            
            // field now is empty 
            // options: 
            // empty before
            // player left by moving
            // player left by pushing
            if (states_[row][col][2] != 0) {
                std::cout << (-1)*states_[row][col][2] << " " << states[row][col][2] << " "; 
                if (moveL[row][col] != 0) std::cout << moveL[row][col] << " "; 
                if (moveR[row][col] != 0) std::cout << moveR[row][col] << " "; 
                if (moveU[row][col] != 0) std::cout << moveU[row][col] << " "; 
                if (moveD[row][col] != 0) std::cout << moveD[row][col] << " "; 

                if (pushL[row][col] != 0) std::cout << pushL[row][col] << " "; 
                if (pushR[row][col] != 0) std::cout << pushR[row][col] << " "; 
                if (pushU[row][col] != 0) std::cout << pushU[row][col] << " "; 
                if (pushD[row][col] != 0) std::cout << pushD[row][col] << " "; 
                std::cout << 0 << std::endl;
            }
        }
    }    
}



int main(int argc, char **argv) {

	if (argc != 2) {
		puts("c USAGE: ./sliding <PUZZLE>");
		return 0;
	}
    std::vector<std::string> input  = loadFormula(argv[1]);
    int height = input.size(); 
    int width = 0; 
    int domainSize = 3; // Worker, Box, Empty 
    //print input sokoban puzzle 

    for (int i = 0; i < input.size(); i++) {
        // std::cout << "c " << input[i] << std::endl;
        if (input[i].size() > width) width = input[i].size();
    }
    // std::cout << height << " x " << width << std::endl;

    // v = 0 -> player
    // v = 1 -> box 
    // v = 2 -> empty 
    v3d states (height, v2d(width, v1d(domainSize, 0)));
    v3d states_ (height, v2d(width, v1d(domainSize, 0)));

    //init state variables 
    int var_counter = 1; 
    int goal_counter = 0;
    bool start = false; 

    for (int row = 0; row < height; row++) {
        for (int col = 0; col < input[row].size(); col++) {
            if (input[row].at(col) == '#' && !start) {
                start = true; 
                continue;
            }
            if (input[row].at(col) != '#' && start) {
                for (int v = 0; v < domainSize; v++) {
                    states[row][col][v] = var_counter;
                    var_counter++;
                    if (input[row].at(col) == '+' || 
                        input[row].at(col) == '*' || 
                        input[row].at(col) == '.') goal_counter ++; 
                }
            }
        }
        start = false;
    }
    goal_counter /= domainSize;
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
    start = false;
   
    int actionStart = var_counter; 
    int move_counter = 0;
    int push_counter = 0;
    start = false;
    for (int row = 0; row < height; row++){
        for (int col = 0; col < input[row].size(); col++) {
            if (input[row].at(col) == '#' && !start){
                start = true; 
                continue;
            }
            if (input[row].at(col) != '#' && start) {
                // L 
                if (col > 1 && input[row].at(col-1) != '#' ) {
                    moveL[row][col] = var_counter;
                    var_counter++;
                    move_counter++;
                    if (col > 2 && input[row].at(col-2) != '#' ) {
                        pushL[row][col] = var_counter; 
                        var_counter++;
                        push_counter++;
                    }
                }
                // R
                if (col < input[row].size()-2 && input[row].at(col+1) != '#') {
                    moveR[row][col] = var_counter;
                    var_counter++;
                    move_counter++;
                    if (col < input[row].size()-3 && input[row].at(col+2) != '#') {
                        pushR[row][col] = var_counter; 
                        var_counter++;
                        push_counter++;
                    }
                }
                // U
                if (row > 1 && col < input[row-1].size() && input[row-1].at(col) != '#') {
                    moveU[row][col] = var_counter;
                    var_counter++;
                    move_counter++;
                    if (row > 2 && col < input[row-2].size() && input[row-2].at(col) != '#') {
                        pushU[row][col] = var_counter; 
                        var_counter++;
                        push_counter++;
                    }
                }
                // D
                if (row < height-2 && input[row+1].at(col) != '#') {
                    moveD[row][col] = var_counter;
                    var_counter++;
                    move_counter++;
                    if (row < height-3 && input[row+2].at(col) != '#') {
                        pushD[row][col] = var_counter; 
                        var_counter++;
                        push_counter++;
                    }
                }
            }
        }
    }
    int actionStop = var_counter;
    int vars = var_counter - 1; 
    

    for (int row = 0; row < height; row++) {
        for (int col = 0; col < width; col++) {
            for (int v = 0; v < domainSize; v++) {
                if (states[row][col][v] != 0) {
                    states_[row][col][v] = var_counter; 
                    var_counter++;
                }
            }
        }
    }
    
    initState(vars, validFields, input, states);
    universalConst(height, width, domainSize, validFields, move_counter, push_counter, vars, 
                   states, actionStart, actionStop, moveL, moveR, moveU, moveD,
                   pushL, pushR, pushU, pushD);
    goalState(vars, goal_counter, input, states);
    transitionConst (height, width, domainSize, vars, validFields, move_counter, push_counter,
                     states, states_, 
                     moveL, moveR, moveU, moveD, 
                     pushL, pushR, pushU, pushD);
                    

    // for (int row = 0; row < height; row++) {
    //     for (int col = 0; col < width; col++) {
    //         std::cout << pushR[row][col] << " ";
    //     }
    //     std::cout << std::endl;
    // }

}