package model;

/**
 * This class represents a {@code Room} seat
 * @author ugmom
 */
public class Seat {
    private static final String SEAT_LOCATION_AND_RESERVER = "Row %d, Column %d (%s)";
    private Person reserver;
    private final int row;
    private final int column;

    /**
     * Constructs a seat
     * @param reserver is the reserver
     * @param row is the row number
     * @param column is the column number
     */
    public Seat(Person reserver, int row, int column) {
        this.reserver = reserver;
        this.row = row;
        this.column = column;
    }

    /**
     * Sets the reserver
     * @param reserver is the new reserver
     */
    public void setReserver(Person reserver) {
        if (reserver == null) {
            throw new IllegalArgumentException("Reserver cannot be null");
        }
        this.reserver = reserver;
    }

    /**
     * Gets the reserver
     * @return the reserver
     */
    public Person getReserver() {
        return reserver;
    }

    //Reminder: Tutorial 4, overwrite Object::toString or else you only get the object reference!
    @Override
    public String toString() {
        return SEAT_LOCATION_AND_RESERVER.formatted(row, column, reserver);
    }
}
