package chesspieces;

/**
 * Defines a position of a chess piece in the game.
 *
 * @author uhnru
 */
public class Position {
    private int column;
    private int row;

    /**
     * Instantiates a position of a chess piece.
     *
     * @param column the column of the piece.
     * @param row the row of the piece.
     */
    public Position(int column, int row) {
        this.column = column;
        this.row = row;
    }

    /**
     * Gets the column of the chess piece.
     *
     * @return the position of the piece.
     */
    public int getColumn() {
        return column;
    }

    /**
     * Gets the row of the chess piece.
     *
     * @return the row of the piece.
     */
    public int getRow() {
        return row;
    }

    /**
     * Checks whether a position is within the bounds of the chess board.
     *
     * @return {@code true} if within the board, {@code false} otherwise.
     */
    public boolean isWithinBounds() {
        return column >= 0 && column < 8 && row >= 0 && row < 8;
    }
}
