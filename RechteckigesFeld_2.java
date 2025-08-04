package Felder04_MehrdimensionaleFelder;

/**
 * 
 * @author Lukas Struppek
 *
 */
public class RechteckigesFeld {

	public static void main(String[] args) {
		// Erzeugung eines Feldes mit der Länge 3 in der ersten Dimension und der Lnge 4
		// in der zweiten Dimension. Das heißt, das Feld besitzt in seiner ersten
		// Dimension drei Referenzen auf drei unterschiedliche Felder, die jeweils die
		// Länge 4 besitzen. Alle Felder sind mit den Werten 0. (default-Wert für
		// double) initialisiert.
		double[][] m = new double[3][4];

		// Mehrdimensionale Felder lassen sich auch schrittweise erzeugen. Hierzu kann
		// beispielsweise eine Schleife eingesetzt werden.
		double[][] m2;
		m2 = new double[3][];
		for (int i = 0; i < 3; i++)
			m2[i] = new double[4];

	}

}
