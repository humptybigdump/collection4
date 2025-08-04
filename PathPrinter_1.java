/*
 * Copyright (c) 2024, KASTEL. All rights reserved.
 */

package edu.kit.kastel.view;

import edu.kit.kastel.model.NearestPath;

/**
 * This class prints a {@link NearestPath path} to the default stream.
 * 
 * @author Programmieren-Team, usxjc
 */
public class PathPrinter {

    private static final char EMPTY_SYMBOL = '-';
    private static final char START_SYMBOL = 'S';
    private static final char END_SYMBOL = 'E';
    private static final int ROW_DIMENSION = 1;
    private static final int COLUMN_DIMENSION = 0;
    private final int pathLength;
    private final char[][] grid;

    /**
     * Creates a new instance.
     *
     * @param path The path that should get printed
     */
    public PathPrinter(NearestPath path) {
        int[][] nearestPath = path.getNearestPath();
        this.pathLength = nearestPath.length;
        this.grid = new char[getHighestValue(nearestPath, ROW_DIMENSION)][getHighestValue(nearestPath, COLUMN_DIMENSION)]; // BUG : swap x & y

        for (int i = 0; i < grid.length; i++) { // BUG : bad Array fill, used references
            for (int j = 0; j < grid[0].length; j++) {
                grid[i][j] = EMPTY_SYMBOL;
            }
        }
        fillVectorExistences(nearestPath, grid);
    }

    /**
     * Prints the path to the default stream.
     */
    public void print() {
        StringBuilder builder = new StringBuilder();
        for (int row = grid.length - 1; row >= 0; row--) {
            builder.append(String.valueOf(grid[row]));
            builder.append(System.lineSeparator());
        }
        System.out.println(builder.toString().trim()); // BUG: extra new line
    }


    private char getVectorOrdinalRepresentation(int ordinal) {
        if (ordinal == 0) { // BUG: wrong check
            return START_SYMBOL;
        } else if (ordinal == pathLength - 1) { // BUG: wrong check
            return END_SYMBOL;
        }
        return String.valueOf(ordinal).charAt(0);
    }

    private void fillVectorExistences(int[][] nearestPath, char[][] grid) {
        for (int i = 0; i < nearestPath.length; i++) {
            int[] vector = nearestPath[i];
            grid[vector[ROW_DIMENSION] - 1][vector[COLUMN_DIMENSION] - 1] =
                    getVectorOrdinalRepresentation(i);
        }
    }

    private static int getHighestValue(int[][] nearestPath, int dimension) {
        int highest = Integer.MIN_VALUE;
        for (int[] vector : nearestPath) {
            highest = Math.max(highest, vector[dimension]);
        }
        return highest;
    }
}