package model;

import exceptions.InvalidRoomSizeException;

import java.util.ArrayList;
import java.util.List;

/**
 * This class represents a {@code Theater} room.
 * @author ugmom
 */
public class Room {
    private static final Person NOBODY = new Person("Vacant", -1);
    public static final String ERROR_INVALID_ROOM_SIZE = "Rooms must at least be 5x5";
    private final Seat[][] seats;

    /**
     * Constructs a room
     * @param rows is the amount of rows
     * @param cols is the amount of columns
     * @throws InvalidRoomSizeException if the row or column count is not at least {@code 5}
     */
    public Room(int rows, int cols) {
        if (rows < 5 || cols < 5) {
            throw new InvalidRoomSizeException(ERROR_INVALID_ROOM_SIZE);
        }

        /*
        The constant NOBODY represents a vacant seat, could be modelled better,
        but this is a simplified booking system.
         */
        this.seats = new Seat[rows][cols];
        for (int row = 0; row < rows; row++) {
            for (int col = 0; col < cols; col++) {
                seats[row][col] = new Seat(NOBODY, row, col);
            }
        }
    }

    /**
     * Verifies the seat numbers is a valid in this theater.
     * @param number is the seat number
     * @return {@code true} if valid {@code false} otherwise
     */
    public boolean validateSeat(SeatNumber number) {
        int row = number.row();
        int col = number.column();

        return row >= 0 && row < seats.length &&
                col >= 0 && col < seats[row].length;
    }

    /**
     * Reserves a seat under a person
     * @param number is the seat number
     * @param reserver is the reserver
     */
    public void reserveSeat(SeatNumber number, Person reserver) {
        int row = number.row();
        int col = number.column();

        seats[row][col].setReserver(reserver);
    }

    /**
     * Checks if the seat number is occupied
     *
     * @param number is the seat number
     * @return {@code true} if occupied {@code false} otherwise
     */
    public boolean isOccupied(SeatNumber number) {
        return !seats[number.row()][number.column()].getReserver().equals(NOBODY);
    }

    /**
     * Gets a list of all active reservations
     * @return a list of all active reservations
     */
    public List<Seat> getAllReservations() {
        //Reminder: Tutorial 5, try to program towards interfaces!
        List<Seat> reservations = new ArrayList<>();
        for (Seat[] seat : seats) {
            //Check every seat
            for (Seat value : seat) {
                //Check if it is vacant
                if (!value.getReserver().equals(NOBODY)) {
                    //Add it to the list of active reservations
                    reservations.add(value);
                }
            }
        }
        return reservations;
    }
}
