package edu.kit.aifb.sudoku;

/**
 * Klasse enthält verschiedene Methoden zum Lösen und Ausgeben eines
 * Sudoku-Felds.
 * 
 * 
 * @author Prog1-Team
 * @version 1.0
 *
 */
public class Solver {
	/**
	 * Überprüft eine einzelne Reihe darauf, ob in diese eine bestimmte Ziffer
	 * eingefügt werden darf.
	 * 
	 * @param field Referenz auf das zu lösende Sudoku-Feld
	 * @param row   Angabe der Reihe, in welche die Zahl eingefügt werden soll
	 * @param value Einzufügende Zahl, die geprüft werden soll
	 * @return true falls es in der Reihe zu keiner Regelverletzung kommt. Ansonsten
	 *         false.
	 */
	public static boolean validRow(int[][] field, int row, int value) {
		for (int column = 0; column < 9; column++) {
			if (field[row][column] == value)
				return false;
		}
		return true;
	}

	/**
	 * Überprüft eine einzelne Spalte darauf, ob in diese eine bestimmte Ziffer
	 * eingefügt werden darf.
	 * 
	 * @param field  Referenz auf das zu lösende Sudoku-Feld
	 * @param column Angabe der Spalte, in welche die Zahl eingefügt werden soll
	 * @param value  Einzufügende Zahl, die geprüft werden soll
	 * @return true falls es in der Spalte zu keiner Regelverletzung kommt.
	 *         Ansonsten false.
	 */
	public static boolean validColumn(int[][] field, int column, int value) {
		for (int row = 0; row < 9; row++) {
			if (field[row][column] == value)
				return false;
		}
		return true;
	}

	/**
	 * Überprüft ein einzelnes Quadrat darauf, ob in diese eine bestimmte Ziffer
	 * eingefügt werden darf.
	 * 
	 * @param field  Referenz auf das zu lösende Sudoku-Feld
	 * @param row    Angabe der Zeile, in welche die Zahl eingefügt werden soll
	 * @param column Angabe der Spalte, in welche die Zahl eingefügt werden soll
	 * @param value  Einzufügende Zahl, die geprüft werden soll
	 * @return true falls es in dem Quadrat zu keiner Regelverletzung kommt.
	 *         Ansonsten false.
	 */
	public static boolean validSquare(int[][] field, int row, int column, int value) {

		// Identifikation der linken, oberen Zelle des entsprechenden 3x3-Teilquadrats.
		int row_start = (row / 3) * 3;
		int column_start = (column / 3) * 3;

		for (row = row_start; row < row_start + 3; row++)
			for (column = column_start; column < column_start + 3; column++)
				if (field[row][column] == value)
					return false;

		return true;
	}

	/**
	 * Klassenmethode prüft, ob in einer einzelnen Zelle eine Ziffer eingefügt
	 * werden darf, ohne dass eine Nebenbedingung verletzt wird.
	 * 
	 * @param field  Referenz auf das zu lösende Sudoku-Feld
	 * @param row    Angabe der Zeile, in welche die Zahl eingefügt werden soll
	 * @param column Angabe der Spalte, in welche die Zahl eingefügt werden soll
	 * @param value  Einzufügende Zahl, die geprüft werden soll
	 * @return true falls es im Spielfeld zu keiner Regelverletzung kommt. Ansonsten
	 *         false.
	 **/
	public static boolean isValid(int[][] field, int row, int column, int value) {
		if (validRow(field, row, value) == false)
			return false;
		else if (validColumn(field, column, value) == false)
			return false;
		else if (validSquare(field, row, column, value) == false)
			return false;
		else
			return true;
	}

	/**
	 * Algorithmus versucht das Problem durch rekursiven Aufruf zu lösen. Dabei wird
	 * direkt auf der Referenz des Spielfeldes gearbeitet.
	 * 
	 * @param field Referenz auf das zu lösende Sudoku-Feld
	 * @return true falls Problem gelöst wurde. Ansonsten false falls Problem im
	 *         aktuellen Zustand nicht gelöst werden kann
	 */
	public static boolean solve(int[][] field) {
		// Durchlaufen von allen Zeilen und Spalten
		for (int row = 0; row < 9; row++) {
			for (int column = 0; column < 9; column++) {
				// Wenn Zelle bereits gefüllt, gehe direkt weiter
				if (field[row][column] != 0)
					continue;

				// Wenn Zelle leer (d.h. Wert == 0), probiere die Zahlen von 1 bis 9
				// nacheinander auf Gültigkeit
				else {
					for (int value = 1; value < 10; value++) {
						if (isValid(field, row, column, value)) {
							// Wenn Zahl zulässig, fülle Zelle
							field[row][column] = value;

							// Rekursiver Methodenaufruf
							if (solve(field) == true)
								return true;
						}
					}
					// Falls Zelle nicht gefüllt werden kann, setze diese wieder auf 0
					// und liefere false zurück
					field[row][column] = 0;
					return false;
				}
			}
		}
		// Wenn Feld keine leeren Zellen mehr enthält, ist es offensichtlich gelöst
		return true;
	}

	/**
	 * Methode zum Ausgeben eines Spielfeldes in einer gut lesbaren Aufbereitung
	 * 
	 * @param field Referenz auf das zu lösende Sudoku-Feld
	 */
	public static void printArray(int[][] field) {
		for (int i = 0; i < field.length; i++) {
			if (i % 3 == 0)
				System.out.println("-------------------------");
			for (int j = 0; j < field[i].length; j++) {
				if (j % 3 == 0)
					System.out.print("| ");
				System.out.print(field[i][j] + " ");
			}
			System.out.println("|");
		}
		System.out.println("-------------------------");
	}

	/**
	 * Klassenmethode überprüft ob das initiale Sudoku-Feld zulässig ist.
	 * 
	 * @param field Zu testendes Feld
	 * @return true, wenn Argument eine zulässige Ausgangssituation darstellt, false
	 *         ansonsten
	 */
	public static boolean validInputField(int[][] field) {
		// Durchlaufen aller Felder
		for (int row = 0; row < 9; row++) {
			for (int column = 0; column < 9; column++) {
				// Wenn Feld bereits vorgegeben ist (Definition: ungleich 0)
				if (field[row][column] != 0) {
					// Zwischenspeichern des Wertes des Feldes
					int value = field[row][column];
					// Setzen des Wertes der Zelle auf 0 (d.h. leer)
					field[row][column] = 0;
					// Prüfen, ob vorheriger Wert zulässigerweise eingesetzt werden dürfte
					if (isValid(field, row, column, value) == false)
						return false;
					// Falls Wert zulässig, setze ihn wieder ein und gehe weiter
					field[row][column] = value;
				}
			}
		}
		return true;
	}

}
