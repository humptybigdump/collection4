import exceptions.InvalidRoomSizeException;
import model.Room;
import model.SeatNumber;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Assertions;

import java.util.Collections;

public class RoomTest {
    private Room ROOM_1;
    private Room ROOM_2;

    /*
    With this, we get a fresh room before each test is executed.
     */
    @BeforeEach
    void setUp() {
        ROOM_1 = new Room(5, 5);
        ROOM_2 = new Room(25, 30);
    }

    @Test
    void testRoom1() {
        Assertions.assertTrue(ROOM_1.validateSeat(new SeatNumber(1, 2, 2)));
        Assertions.assertFalse(ROOM_1.validateSeat(new SeatNumber(1, 6, 6)));
        Assertions.assertNotEquals(ROOM_1, ROOM_2);
        Assertions.assertThrows(InvalidRoomSizeException.class, () -> new Room(1, 1));
    }

    @Test
    void testRoom2() {
        Assertions.assertEquals(Collections.emptyList(), ROOM_2.getAllReservations());
    }
}
