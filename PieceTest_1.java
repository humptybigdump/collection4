import org.junit.*;
import static org.junit.Assert.*;
import java.io.*;

public class PieceTest{
	
	@Test
	public void testCreateNewPieceInstance(){
		Piece newPiece = new Piece(10, " ");
	}

	@Test 
	public void testGetSize(){
		int a = (int)(Math.random() * 100);
		String b = ""+(Math.random() * 26);
		Piece newPiece = new Piece(a, b);

		int a_get = newPiece.get_size();
		assertTrue("newPiece.get_size() should return correct size", a == a_get); 
	}

	@Test
	public void testGetColor(){
		int a = (int)(Math.random() * 100);
		String b = ""+(Math.random() * 26);
		Piece newPiece = new Piece(a, b);

		String b_get = newPiece.get_color();
		assertTrue("newPiece.get_color() should return correct color", b == b_get); 
	}

	@Test
	public void testBelow(){
		int a = (int)(Math.random() * 100);
		String b = "string";
		Piece newPiece = new Piece(a, b);
		Piece newPiece2 = new Piece(a, b);
		Piece newPiece3 = new Piece(a, b);

		newPiece.set_below(newPiece2);
		newPiece2.set_below(newPiece3);
		
		assertTrue("newPiece.get_below() should return correct piece set by newPiece.set_below()", newPiece.get_below().get_below() == newPiece3);
	}
}
