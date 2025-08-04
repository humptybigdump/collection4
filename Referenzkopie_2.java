package Felder05_Referenzen;

/**
 * 
 * @author Lukas Struppek
 *
 */
public class Referenzkopie {

	public static void main(String[] args) {
		int[] feld1 = { 1, 2, 3, 4, 5 };
		int[] feld2 = { 1, 2, 3, 4, 5 };
		// Hier findet eine Referenzkopie statt
		int[] feld3 = feld1;

		// Liefert false zurück, da feld1 und feld2 unterschiedliche Referenzen besitzen
		System.out.println(feld1 == feld2);
		// Liefert true zurück, da feld1 und feld3 auf dasselbe Objekt verweisen
		System.out.println(feld1 == feld3);
		// Liefert false zurück, da feld2 und feld3 unterschiedliche Referenzen besitzen
		System.out.println(feld2 == feld3);
	}
}
