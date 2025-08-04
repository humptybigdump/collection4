package chesspieces;

import java.util.ArrayList;

/**
 * Implements a pawn as a {@link ChessPiece} in a chess board.
 *
 * @author uhnru
 */
public class Pawn extends ChessPiece {
    private boolean hasMoved;

    /**
     * Creates a pawn in a chess board.
     *
     * @param column the starting column of the pawn.
     * @param row the starting row of the pawn.
     * @param color the color of the pawn.
     */
    public Pawn(int column, int row, String color) {
        super(column, row, color);
    }

    /**
     * Calculates all valid moves for the pawn.
     * A pawn can move one forward (dependent on {@code color}).
     * If it hasn't moved, a pawn can move two forward.
     *
     * @return all valid moves.
     */
    @Override
    public ArrayList<Position> getValidMoves() {
        ArrayList<Position> validMoves = new ArrayList<>();
        int direction = getColor().equals("White") ? 1 : -1;
        int newColumn = getPosition().getColumn();
        int newRow = getPosition().getRow() + direction;
        Position moveForwardOne = new Position(newColumn, newRow);

        if (moveForwardOne.isWithinBounds()) {
            validMoves.add(moveForwardOne);
        }

        if (!hasMoved) {
            newRow = getPosition().getRow() + 2 * direction;
            Position moveForwardTwo = new Position(newColumn, newRow);

            if (moveForwardTwo.isWithinBounds()) {
                validMoves.add(moveForwardTwo);
            }
        }

        hasMoved = true;

        return validMoves;
    }
}
