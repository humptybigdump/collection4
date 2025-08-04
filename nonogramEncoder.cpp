
// #include "cadical.hpp"

// #include <iostream>
// #include <stdlib.h>
// #include <stdio.h>
// #include <ctype.h>
// #include <vector>
// #include <sstream> 
// #include <string.h> 
// #include <tuple>
// #include <cstdio>
// #include <memory>
// #include <stdexcept>
// #include <array>
// #include <fstream>
#include <iostream>
#include <stdlib.h>
#include <stdio.h>
#include <ctype.h>
#include <vector>
#include <string>
#include <sstream> 
#include <algorithm>

using namespace std;

int width;
int height; 
int numVariables;
int amountCells;
static int amountNumbers = 2; 
struct Clause {
    int numLits;
    std::vector<int> lits;
};
std::vector<Clause> clauses; 
std::vector<vector<int>> row_c;
vector<vector<int>> col_c; 
vector<vector<vector<int>>> variables;
std::vector<int> solution; 
std::string resString;
int varcounter; 
struct Block {
    int blocksize; 
    int color; 
    int order; 
    bool operator<(const Block& rhs) const {
        return (this->order < rhs.order);
    }
};
struct RowAction {
    vector<Block> blocks; 
    int variable; 
    int row;
};
struct ColAction {
    vector<Block> blocks; 
    int variable; 
    int col;
};

void printClause(const Clause& cls) {
    for (int li = 0; li < cls.numLits; li++) {
        printf("%d ", cls.lits[li]);
    }
    printf("0 \n");
}

void printBlock(const Block& block) {
    if (block.color == 0) printf("-%i ", block.blocksize);
    else if (block.color == 1) printf(" %i(%i) ", block.blocksize, block.order);
        else printf("idg");
}

void printCNF() {
    printf("p cnf %i %lu\n", varcounter - 1, clauses.size());
    for (size_t i = 0; i < clauses.size(); i++) {
        printClause(clauses[i]);
    }
}

vector<vector<Block>> findPermutations(vector<Block> in) { 
    vector<vector<Block>> out; 
    sort(in.begin(), in.end()); 
    do {
        out.push_back(in);
        } while (next_permutation(in.begin(), in.end()));
    return out; 
} 

vector<vector<Block>> clean(vector<vector<Block>> vec) {
    vector<vector<Block>> out; 
    vector <int> remove; 
    for (int i = 0; i < vec.size(); i++) {
        bool keep = true;
        int curr_order = 0; 
        for (int j = 0; j < vec[i].size(); j++) {
            if (vec[i][j].color == 1) {
                if (j < vec[i].size() - 1 && vec[i][j + 1].color == 1) {
                    keep = false; 
                    break; 
                } 
                if (vec[i][j].order < curr_order) {
                    keep = false; 
                    break; 
                }
                curr_order = vec[i][j].order; 
            }
        }
        if (keep) out.push_back(vec[i]);
    }
    return out;
}

void loadPuzzle (char* in) {
    std::string input = in;
    std::string tmp; 
    std::stringstream check(input);
    getline(check, tmp, ','); 
    width = atoi(tmp.c_str());
    getline(check, tmp, ':');
    height = atoi(tmp.c_str());
    
    for (int row = 0; row < height; row++) {
        std::vector<int> tmp_vec;
        getline(check, tmp, ';'); 
        stringstream val_s(tmp);
        std::string val; 
        while (getline(val_s,val,',')) {
            tmp_vec.push_back(atoi(val.c_str()));
        }
        row_c.push_back(tmp_vec);
    }

    for (int col = 0; col < width; col++) {
        std::vector<int> tmp_vec;
        getline(check, tmp, ';'); 
        stringstream val_s(tmp);
        std::string val; 
        while (getline(val_s,val,',')) {
            tmp_vec.push_back(atoi(val.c_str()));
        }
        col_c.push_back(tmp_vec);
    }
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
            for (int k = 0; k < amountNumbers; k++) {
                tmp1d.push_back(varcounter);
                varcounter++;
            }
            tmp2d.push_back(tmp1d);
        }
        variables.push_back(tmp2d);
    }
}

void field_constraints() {
    // for each cell a, a has to have at least 1 color 
    for (int row = 0; row < height; row++) {
        for (int col = 0; col < width; col++) {
            Clause clause; 
            for (int color = 0; color < amountNumbers; color++) {
                clause.lits.push_back(variables[row][col][color]);
            }
            clause.numLits = clause.lits.size();
            clauses.push_back(clause);    
        }
        
    }
    // for each cell a, a can have at most 1 color 
    for (int row = 0; row < height; row++) {
        for (int col = 0; col < width; col++) {
            for (int color1 = 0; color1 < amountNumbers; color1++) {
                for (int color2 = color1 + 1; color2 < amountNumbers; color2++) {
                    Clause clause; 
                    clause.lits.push_back((-1) * variables[row][col][color1]);
                    clause.lits.push_back((-1) * variables[row][col][color2]);
                    clause.numLits = clause.lits.size();
                    clauses.push_back(clause);             
                }
            }
        }
    }
}

void row_constraints (vector<vector<vector<Block>>> row_pos) {
    vector<vector<RowAction>> row_actions; 
    for (int row = 0; row < row_pos.size(); row++) {
        vector<RowAction> tmp; 
        for (auto blocks : row_pos[row]) {
            RowAction action; 
            for (auto block : blocks) action.blocks.push_back(block);
            action.variable = varcounter; 
            action.row = row;
            varcounter ++;
            tmp.push_back(action);    
        }
        row_actions.push_back(tmp);
    }

    // add implication for each possible row position for each row 
    for (auto row : row_actions) {
        for (auto action : row) {
            int idx = 0; 
            for (auto block : action.blocks) {
                for (int i = 0; i < block.blocksize; i++) {
                    Clause clause;
                    clause.lits.push_back((-1) * action.variable); 
                    clause.lits.push_back(variables[action.row][idx + i][block.color]);
                    clause.numLits = clause.lits.size();
                    clauses.push_back(clause);
                }
                idx += block.blocksize;
            }
        }

    }
    
    // at least one row position
    for (auto row : row_actions) {
        Clause clause; 
        for (auto action : row) {
            clause.lits.push_back(action.variable); 
        }
        clause.numLits = clause.lits.size();
        clauses.push_back(clause);
    }
    
    
    // at most one row postion 
    for (auto row : row_actions) {
        for (int i = 0; i < row.size(); i++) {
            for (int j = i + 1; j < row.size(); j++) {
                Clause clause; 
                clause.lits.push_back((-1) * row[i].variable);
                clause.lits.push_back((-1) * row[j].variable);
                clause.numLits = clause.lits.size();
                clauses.push_back(clause);            
            }
        }    
    }
    
}

void col_constraints (vector<vector<vector<Block>>> col_pos) {
    vector<vector<ColAction>> col_actions; 
    for (int col = 0; col < col_pos.size(); col++) {
        vector<ColAction> tmp; 
        for (auto blocks : col_pos[col]) {
            ColAction action; 
            for (auto block : blocks) action.blocks.push_back(block);
            action.variable = varcounter; 
            action.col = col;
            varcounter ++;
            tmp.push_back(action);    
        }
        col_actions.push_back(tmp);
    }

    // add implication for each possible row position for each row 
    for (auto row : col_actions) {
        for (auto action : row) {
            int idx = 0; 
            for (auto block : action.blocks) {
                for (int i = 0; i < block.blocksize; i++) {
                    Clause clause;
                    clause.lits.push_back((-1) * action.variable); 
                    clause.lits.push_back(variables[idx + i][action.col][block.color]);
                    clause.numLits = clause.lits.size();
                    clauses.push_back(clause);
                }
                idx += block.blocksize;
            }
        }
    }
    
    // at least one row position
    for (auto row : col_actions) {
        Clause clause; 
        for (auto action : row) {
            clause.lits.push_back(action.variable); 
        }
        clause.numLits = clause.lits.size();
        clauses.push_back(clause);
    }
    
    
    // at most one row postion 
    for (auto col : col_actions) {
        for (int i = 0; i < col.size(); i++) {
            for (int j = i + 1; j < col.size(); j++) {
                Clause clause;
                clause.lits.push_back((-1) * col[i].variable);
                clause.lits.push_back((-1) * col[j].variable);
                clause.numLits = clause.lits.size();
                clauses.push_back(clause);            
            }
        }    
    }   
}


vector<vector<Block>> init_positions(vector<vector<int>> vec, int n) {
    vector<vector<Block>> out; 
    for (auto row : vec) {
        vector<Block> tmp; 
        int counter = 0;
        if (row[0] != 0) {
            for (int i = 0; i < row.size(); i++) {
                Block block; 
                block.blocksize = row[i];
                block.color = 1;
                block.order = i; // -row[i];
                tmp.push_back(block);
                counter += row[i];
            }
        }
        for (int i = counter + 1; i <= n; i++) {
            Block block;
            block.blocksize = 1; 
            block.color = 0; 
            block.order = row.size(); 
            tmp.push_back(block);
        }
        out.push_back(tmp);
    }
    return out;
}
    


int main(int argc, char** argv) {
    
    if (argc != 2) {
        printf("(Encoder) ERROR: wrong amount of arguments\n");
        return 1;
    }

    varcounter = 1;
    loadPuzzle(argv[1]);
    init_fieldvars(); 
    field_constraints();

    vector<vector<Block>> row_blocks = init_positions(row_c, width);
    vector<vector<Block>> col_blocks = init_positions(col_c, height);

    vector<vector<vector<Block>>> row_pos;
    for (auto blocks: row_blocks) {
        vector<vector<Block>> tmp = clean(findPermutations(blocks));
        row_pos.push_back(tmp);
    }
    vector<vector<vector<Block>>> col_pos;
    for (auto blocks: col_blocks) {
        vector<vector<Block>> tmp = clean(findPermutations(blocks));
        col_pos.push_back(tmp);
    }

    row_constraints(row_pos);
    col_constraints(col_pos);

    printCNF();
}
