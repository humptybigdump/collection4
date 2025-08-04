package Felder05_Referenzen;

/**
 * 
 * @author Lukas Struppek
 * 
 *
 */
public class Referenzvergleich {

	public static void main(String[] args) {
		// Erzeugung zwei identischer Felder, die jedoch an unterschiedlichen Stellen im
		// Arbeitsspeicher liegen. Entsprechend sind auch die Referenzen der beiden
		// Variablen feld1 und feld2 verschieden.
		int[] feld1 = { 1, 2, 3, 4, 5 };
		int[] feld2 = { 1, 2, 3, 4, 5 };
		System.out.println(feld1 == feld2);

		// Referenzkopie, wodurch die Variable feld3 auf dasselbe Objekt wie feld1 im
		// Arbeitsspeicher verweist.
		int[] feld3 = feld1;
	}

}
