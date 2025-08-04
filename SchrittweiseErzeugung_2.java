package Felder04_MehrdimensionaleFelder;

/**
 * 
 * @author Lukas Struppek
 *
 */
public class SchrittweiseErzeugung {

	public static void main(String[] args) {
		// Liefert einen Fehler, da die höheren Dimensionen noch nicht erzeugt worden
		// sind
		int[][][] big = new int[][][5];
		
		// Erzeugt zunächst die erste Dimension. Damit wird festgelegt, dass die erste
		// Dimension fünf zweidimensionale Felder enthält. Wie diese konkret aussehen,
		// ist noch nicht festgelegt.
		int[][][] big2 = new int[5][][];
		
		// Dieser Zugriff führt zu einer NullPointerException, da die tieferen
		// Dimensionen noch nicht erzeugt worden sind und aktuell noch den Wert null
		// besitzen.
		big2[0][0][0] = 3;
		
		// Das erste zweidimensionale Feld enthält wieder drei eindimensionale Felder.
		// Wie diese strukturiert sind, ist noch nicht festgelegt.
		big2[0] = new int[3][];
		
		// Fehler, da ein zweidimensionales Feld erwartet wird. Es ist wichtig, dass die
		// Anzahl an verbleibenden Dimensionen stets bei der Erzeugung angegeben wird in
		// Form von eckigen Klammerpaaren.
		big2[1] = new int[6];
		
		// Erzeugung eines eindimensionalen Feldes, welches die dritte Dimension bildet.
		big2[0][1] = new int[7];
	}
}
