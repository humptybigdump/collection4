package exceptions;
//Self written Exception

/**
 * Represents an exception when an invalid room is given
 * @author ugmom
 */
public class RoomNotFoundException extends RuntimeException {
    /**
     * Constructs the exception
     * @param message is the error message
     */
    public RoomNotFoundException(String message) {
        super(message);
    }
}
