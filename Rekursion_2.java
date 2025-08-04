package edu.kit.aifb.prog1.debugging;

/**
 * Klasse dient dazu, die Verwendung des Aufruf-Stacks beim Einsatz des
 * Debuggers für rekursive Methoden zu demonstrieren.
 * 
 * @author Lukas Struppek
 * @version 1.0
 */
public class Rekursion {

	/**
	 * Rekursive Implementierung zur Berechnung der Fakultät des Arguments
	 * 
	 * @param x Zu berechnende Fakultät
	 * @return Fakultät von x
	 */
	public static int fak(int x) {
		if (x <= 1)
			return 1;
		else
			return x * fak(x - 1);
	}

	public static void main(String[] args) {
		System.out.println(fak(5));
	}

}
