package edu.kit.aifb.prog1.softwaretests;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

/**
 * Test-Klasse zur Validierung der Methode istSchaltjahr(int) aus der Klasse
 * Schaltjahr.
 * 
 * @author Prog1-Team
 * @version 1.0
 */
class SchaltjahrTest {

	/**
	 * Test-Methode zur Durchführung von Unit-Tests mit JUnit. Annotation @Test
	 * deklariert Methode als Test-Methode.
	 */
	@Test
	void testIstSchaltjahr() {
		assertTrue(Schaltjahr.istSchaltjahr(1904));
		assertFalse(Schaltjahr.istSchaltjahr(1903));
		assertFalse(Schaltjahr.istSchaltjahr(1900));
		assertTrue(Schaltjahr.istSchaltjahr(2000));
	}
}
