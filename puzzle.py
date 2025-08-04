"""
@author	Ge Li, ge.li@kit.edu
@brief Puzzle environment
@detail inspired and modified from 
https://github.com/rmssoares/8Puzzle-StateSpaceSearches
"""

import random


class TilePuzzle:
    """
    Class of Puzzle environment
    """

    def __init__(self,
                 size: int = 3):
        """
        Initialize a puzzle board given a size
        Args:
            size: height and width of puzzle board
        """
        self.size = size
        self.state = []

        # Coordinates of zero tile
        self.zero = (0, 0)

        # Possible movements, Up, Down, Left, Right
        self.moves = ["U", "D", "L", "R"]

        # Fill board with tiles 1-8
        count = 1
        for i in range(0, size):
            self.state.append([])
            for j in range(0, size):
                self.state[i].append(count)
                count += 1
        self.state[size - 1][size - 1] = 0
        self.zero = (size - 1, size - 1)

    def readPuzzle(self, string):
        """
        Read puzzle state from string
        Args:
            string: description of puzzle tile order

        Returns:
            None

        """
        a = string.split(" ")
        count = 0
        for i in range(0, self.size):
            for j in range(0, self.size):
                if int(a[count]) == 0:
                    self.zero = (i, j)
                self.state[i][j] = int(a[count])
                count += 1

    def checkPuzzle(self):
        """
        Check if all puzzle tiles are back to their original order
        Returns:
            True if all puzzle tiles have back to original order
        """
        count = 1
        for i in range(0, self.size):
            for j in range(0, self.size):
                if self.state[i][j] != (count % (self.size * self.size)):
                    return False
                count += 1
        return True

    def swap(self, p1, p2):
        """
        Swap two pieces of puzzle tiles
        Args:
            p1: piece #1
            p2: piece #2

        Returns:
            None

        """
        (x1, y1) = p1
        (x2, y2) = p2
        self.state[x1][y1], self.state[x2][y2] = \
            self.state[x2][y2], self.state[x1][y1]

    def up(self):
        """
        Swap 'zero' tile with its 'upper' tile
        Returns:
            None

        """
        if self.zero[0] != 0:
            self.swap((self.zero[0] - 1, self.zero[1]), self.zero)
            self.zero = (self.zero[0] - 1, self.zero[1])

    def down(self):
        """
        Swap 'zero' tile with its 'downer' tile
        Returns:
            None
        """
        if self.zero[0] != self.size - 1:
            self.swap((self.zero[0] + 1, self.zero[1]), self.zero)
            self.zero = (self.zero[0] + 1, self.zero[1])

    def left(self):
        """
        Swap 'zero' tile with its 'lefter' tile
        Returns:
            None

        """
        if self.zero[1] != 0:
            self.swap((self.zero[0], self.zero[1] - 1), self.zero)
            self.zero = (self.zero[0], self.zero[1] - 1)

    def right(self):
        """
        Swap 'zero' tile with its 'righter' tile
        Returns:
            None
        """
        if self.zero[1] != self.size - 1:
            self.swap((self.zero[0], self.zero[1] + 1), self.zero)
            self.zero = (self.zero[0], self.zero[1] + 1)

    def printPuzzle(self):
        """
        Print out current puzzle board
        Returns:
            None
        """
        print("********************")
        for i in range(0, self.size):
            print(self.state[i])

    def doMove(self, move):
        """
        Let's move!
        Args:
            move: command

        Returns:
            None

        """
        if move == "U":
            self.up()
        if move == "D":
            self.down()
        if move == "L":
            self.left()
        if move == "R":
            self.right()

    def permute(self, numPerm):
        """
        Permute puzzle tiles and create a game
        Args:
            numPerm: num of permute times

        Returns:
            None
        """
        random.seed(0)
        for i in range(0, numPerm):
            self.doMove(self.moves[random.randint(0, 3)])

    def parseMoveSequence(self, string):
        """
        Parse move command sequence
        Args:
            string: command sequence

        Returns:
            None
        """
        for m in string:
            self.doMove(m)

    # End of class definition TilePuzzle
