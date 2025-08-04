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


std::string exec(const char* cmd) {
    std::array<char, 128> buffer;
    std::string result;
    std::unique_ptr<FILE, decltype(&pclose)> pipe(popen(cmd, "r"), pclose);
    if (!pipe) {
        throw std::runtime_error("popen() failed!");
    }
    while (fgets(buffer.data(), buffer.size(), pipe.get()) != nullptr) {
        result += buffer.data();
    }
    return result;
}

void initState(int height, int width, std::vector<std::string> init, v3d states, int amountA) {
    int vars = height*width*height*width + amountA; 
    int clauses = height*width;     
    std::cout << "i cnf " << vars << " " << clauses << std::endl;
    for (int row = 0; row < height; row++) {
        for (int col = 0; col < width; col++) {
            switch (init[row].at(col))
            {
            case '1':
                std::cout << states[row+1][col+1][1] << " " << 0 << std::endl;
                break;
            case '2':
                std::cout << states[row+1][col+1][2] << " " << 0 << std::endl;
                break;
            case '3':
                std::cout << states[row+1][col+1][3] << " " << 0 << std::endl;
                break;
            case '4':
                std::cout << states[row+1][col+1][4] << " " << 0 << std::endl;
                break;                            
            case '5':
                std::cout << states[row+1][col+1][5] << " " << 0 << std::endl;
                break;
            case '6':
                std::cout << states[row+1][col+1][6] << " " << 0 << std::endl;
                break;
            case '7':
                std::cout << states[row+1][col+1][7] << " " << 0 << std::endl;
                break;
            case '8':
                std::cout << states[row+1][col+1][8] << " " << 0 << std::endl;
                break;
            case '9':
                std::cout << states[row+1][col+1][9] << " " << 0 << std::endl;
                break;                            
            case 'A':
                std::cout << states[row+1][col+1][10] << " " << 0 << std::endl;
                break;                
            case 'B':
                std::cout << states[row+1][col+1][11] << " " << 0 << std::endl;
                break;
            case 'C':
                std::cout << states[row+1][col+1][12] << " " << 0 << std::endl;
                break;                            
            case 'D':
                std::cout << states[row+1][col+1][13] << " " << 0 << std::endl;
                break;                                
            case 'E':
                std::cout << states[row+1][col+1][14] << " " << 0 << std::endl;
                break;
            case 'F':
                std::cout << states[row+1][col+1][15] << " " << 0 << std::endl;
                break;                            
            case '0':
                std::cout << states[row+1][col+1][height*width] << " " << 0 << std::endl;
                break;                            
            default:
                break;
            }
        }
    }
}

void goalState (int height, int width, v3d states, int amountA) {
    int vars = height*width*height*width + amountA;
    int clauses = height*width;
    std::cout << "g cnf " << vars << " " << clauses << std::endl;
    for (int i = 0; i < height*width-1; i++) {
        int row = i / width + 1; 
        int col = i % width + 1; 
        int v = i + 1;
        std::cout << states[row][col][v] << " " << 0 << std::endl;
    }
    std::cout << states[height][width][height*width] << " " << 0 << std::endl;
}


void universalConst (int height, int width, int domainSize, v3d states, v6d actions, int actionsStart, int actionsStop) {
    int vars = height * width * domainSize + actionsStop - actionsStart;
    // int vars = height * width * domainSize;
    int clauses = width*height 
                + width*height*binomialCoeff(domainSize, 2)
                + (actionsStop-actionsStart)*2 
                + binomialCoeff(actionsStop-actionsStart, 2);         
    std::cout << "u cnf " << vars << " " << clauses << std::endl;
    // each field needs at least 1 value
    for (int row = 1; row <= height; row++) {
        for (int col = 1; col <= width; col++) {
            for (int v = 1; v <= domainSize; v++) {
                std::cout << states[row][col][v] << " "; 
            }
            std::cout << 0 << std::endl;
        }
    }
    // each field can have at most 1 value 
    for (int row = 1; row <= height; row++) {
        for (int col = 1; col <= width; col++) {
            for (int v1 = 1; v1 <= domainSize; v1++) {
                for (int v2 = v1+1; v2 <= domainSize; v2++) {
                    std::cout << (-1)*states[row][col][v1] << " " << (-1)*states[row][col][v2] << " " << 0 << std::endl; 
                }
            }
        }
    }
    // precond [incredibly inefficient, only doable because width,height max 4]
    for (int row1 = 1; row1 <= height; row1++) {
        for (int col1 = 1; col1 <= width; col1++) {
            for (int v1 = 1; v1 <= domainSize; v1++) {
                for (int row2 = 1; row2 <= height; row2++) {
                    for (int col2 = 1; col2 <= width; col2++) {
                        for (int v2 = 1; v2 <= domainSize; v2++) {
                            // each action has 2 precons, one of which should always include 0 (== 9) 
                            if (actions[row1][col1][v1][row2][col2][v2] != 0){
                                int a = actions[row1][col1][v1][row2][col2][v2]; 
                                int b1 = states[row1][col1][v1];
                                int b2 = states[row2][col2][v2];
                                std::cout << (-1)*a << " " << b1 << " " << 0 << std::endl; 
                                std::cout << (-1)*a << " " << b2 << " " << 0 << std::endl;
                            }
                        }
                    }
                }
            }
        }
    }
    // at most one action can be taken 
    for(int i = actionsStart; i < actionsStop; i++) {
        for (int j = i+1; j < actionsStop; j++) {
            std::cout << (-1)*i << " " << (-1)*j << " " << 0 << std::endl;
        }
    }
}

void transitionConst (int height, int width, int domainSize, int amountA, v3d states, v3d states_, v6d actions) {
    int vars = height*width*domainSize + height*width*domainSize + amountA + amountA; 
    // int vars = height*width*domainSize + height*width*domainSize; 
    int clauses = amountA*2 + height*width*(domainSize-1);
    std::cout << "t cnf " << vars << " " << clauses << " " << std::endl;
    // postcond
    for (int row1 = 1; row1 <= height; row1++) {
        for (int col1 = 1; col1 <= width; col1++) {
            for (int v1 = 1; v1 <= domainSize; v1++) {
                for (int row2 = 1; row2 <= height; row2++) {
                    for (int col2 = 1; col2 <= width; col2++) {
                        for (int v2 = 1; v2 <= domainSize; v2++) {
                            // each action has 2 effects, values of precon get swapped -> new state
                            if (actions[row1][col1][v1][row2][col2][v2] != 0){
                                int a = actions[row1][col1][v1][row2][col2][v2]; 
                                int b1_ = states_[row1][col1][v2];
                                int b2_ = states_[row2][col2][v1];
                                std::cout << (-1)*a << " " << b1_ << " " << 0 << std::endl; 
                                std::cout << (-1)*a << " " << b2_ << " " << 0 << std::endl;
                            }
                        }
                    }
                }
            }
        }
    }
    // either new state, is not new, or one of respective actions with state as postcond were taken 
    for (int row1 = 1; row1 <= height; row1++) {
        for (int col1 = 1; col1 <= width; col1++) {
            for (int v1 = 1; v1 <= domainSize-1; v1++) {
                // std::cout << "start" << std::endl;
                int b_ = states_[row1][col1][v1];
                int b = states[row1][col1][v1];
                std::cout << (-1)*b_ << " " << b << " ";
                for (int row2 = 1; row2 <= height; row2++) {
                    for (int col2 = 1; col2 <= width; col2++) {
                        if (actions[row2][col2][v1][row1][col1][domainSize] != 0) {
                        // if (actions[row1][col1][domainSize][row2][col2][v1] != 0) {
                            // std::cout << row2 << " " << col2 << " " << v1 << " " << row1 << " " << col1 << " " << domainSize << std::endl;
                            int a = actions[row2][col2][v1][row1][col1][domainSize];
                            std::cout << a << " ";
                        }
                    }
                }
                std::cout << 0 << std::endl;
                // std::cout << "stop" << std::endl;
            }
        }
    }
}



int main(int argc, char **argv) {

	if (argc != 2) {
		puts("c USAGE: ./sliding <PUZZLE>");
		return 0;
	}

    std::string input = argv[1];
    std::vector<std::string> split;
    std::string tmp; 
    std::stringstream check(input);

    while(getline(check, tmp, '-')) {
        split.push_back(tmp);
    } 

    int height = split.size(); 
    int width = split[0].size();
    int domainSize = height * width; 


               
    std::cout << "c Split Input " << height << "x" << width << ":" << std::endl;   
    for (u_int i = 0; i < split.size(); i++) {
        std::cout << "c " <<  split[i] << std::endl;   
    }   



    v3d states(height+1, v2d(width+1, v1d(domainSize+1, 0)));
    v3d states_(height+1, v2d(width+1, v1d(domainSize+1, 0)));
    v6d actions(height+1, v5d(width+1, v4d(domainSize+1, v3d(height+1, v2d(width+1, v1d(domainSize+1, 0))))));

    int counter = 1; 
    for (int row = 1; row <= height; row++) {
        for (int col = 1; col <= width; col++) {
            for (int v = 1; v <= domainSize; v++) {
                states[row][col][v] = counter; 
                counter++;
            }
        }
    }

    /**
     * 
     * ACTIONS: 
     * row1,col1,v1,row2,col2,v2
     * pre  : row1,col1 has value v1
     *        row2,col2 has value v2
     * post : row1,col1 has value v2 
     *        row2,col2 has value v1
     * 
     * */
    /**
     * 
     * (1     ,1) --- (1     ,width)
     *   -               -
     *   -               - 
     *   -               -
     * (height,1) --- (height,width)
     * 
     * */
    int actionsStart = counter; 
    //corner actions 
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
    int actionsStop = counter;
    int amountA = actionsStop-actionsStart; 

    for (int row = 1; row <= height; row++) {
        for (int col = 1; col <= width; col++) {
            for (int v = 1; v <= domainSize; v++) {
                states_[row][col][v] = counter; 
                counter++;
            }
        }
    }


    initState(height,width,split,states,amountA);
    universalConst (height,width,domainSize,states,actions,actionsStart,actionsStop);
    goalState(height,width,states,amountA);
    transitionConst (height,width,domainSize,amountA,states,states_,actions);



    return 0;

}