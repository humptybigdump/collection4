package Felder05_Referenzen;

/**
 * 
 * @author Lukas Struppek
 *
 */
public class NullReferenz {

	public static void main(String[] args) {
		// Feld wird mit einer null-Referenz initialisiert
		float[] f = null;
		// Konsolenausgabe von null möglich
		System.out.println(f);
		// Zugriff auf Eigenschaften und Methoden von null-Referenz liefert zur Laufzeit
		// eine java.lang.NullPointerException.
		System.out.println(f.length);
	}
}
