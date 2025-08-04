#ifndef SOKOBAN_HPP
#define SOKOBAN_HPP

#include <string>
#include <fstream>
#include <vector>
#include <algorithm>

class Sokoban {
public:
    struct Block {
        bool hasWall = false;
        bool hasPlayer = false;
        bool hasBox = false;
        bool isGoal = false;
        bool reachable = false;
        int reachableId = -1; // a number assigned for each reachable tile

        Block(char c) {
            switch(c) {
                case '#':
                    hasWall = true;
                    break;
                case '@':
                    hasPlayer = true;
                    break;
                case '+':
                    hasPlayer = true;
                    isGoal = true;
                    break;
                case '$':
                    hasBox = true;
                    break;
                case '*':
                    hasBox = true;
                    isGoal = true;
                    break;
                case '.':
                    isGoal = true;
                    break;
            }
        }
    };

    struct Coord {
        unsigned int x;
        unsigned int y;
    };

public:
    Sokoban(const std::string &path) {
        std::ifstream file(path);

        // read file
        std::string line;
        width = 0;
        while(std::getline(file, line)) {
            map.push_back(std::vector<Block>());

            for(char c : line) {
                map.back().push_back(Block(c));
            }

            width = std::max(width, static_cast<unsigned int>(line.size()));
        }

        height = map.size();

        // make map square
        for(auto& line : map) {
            for(unsigned int i = line.size(); i < width; i++)
                line.push_back(Block(' '));
        }

        // find coords
        for(unsigned int y = 0; y < height; y++) {
            for(unsigned int x = 0; x < width; x++) {
                if(map[y][x].hasPlayer)
                    playerPos = Coord{x, y};
                if(map[y][x].isGoal)
                    goalPos.push_back(Coord{x, y});
            }
        }

        // flood fill reachability
        map[playerPos.y][playerPos.x].reachable = true;
        bool somethingChanged = true;
        while(somethingChanged) {
            somethingChanged = false;
            for(unsigned int y = 0; y < height; y++) {
                for(unsigned int x = 0; x < width; x++) {

                    if(map[y][x].hasWall || map[y][x].reachable)
                        continue;
                    
                    if((x > 0          && map[y][x-1].reachable)
                    || (y > 0          && map[y-1][x].reachable)
                    || (x < width - 1  && map[y][x+1].reachable)
                    || (y < height - 1 && map[y+1][x].reachable)) {
                        map[y][x].reachable = true;
                        somethingChanged = true;
                    }
                }
            }
        }

        // assign reachable numbers
        numReachable = 0;
        for(unsigned int y = 0; y < height; y++) {
            for(unsigned int x = 0; x < width; x++) {
                if(map[y][x].reachable)
                    map[y][x].reachableId = numReachable++;
            }
        }
    }

    // map[Y][X] with [0][0] in top left corner
    std::vector<std::vector<Block>> map;

    unsigned int width, height;

    Coord playerPos;
    std::vector<Coord> goalPos;

    unsigned int numReachable;

    Block& getWithId(int id) {
        for(unsigned int y = 0; y < height; y++) {
            for(unsigned int x = 0; x < width; x++) {
                if(map[y][x].reachableId == id)
                    return map[y][x];
            }
        }
        std::cout << "c ERROR: tried getWithId(" << id << ")" << ", but numReachable is " << numReachable << std::endl;
        static Block b(' ');
        return b;
    }
};

#endif