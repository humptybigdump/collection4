package edu.kit.aifb.prog1.softwaretests;

/**
 * (Fehlerhafte) Implementierung zur Bestimmung von Schaltjahren. Dient als
 * Einführungsbeispiel in den Umgang mit Unit-Tests.
 * 
 * @author Lukas Struppek
 * @version 1.0
 */
public class Schaltjahr {
	/**
	 * Methode prüft für eine eingegebene Jahreszahl, ob es sich bei dem Jahr um ein
	 * Schaltjahr handelt.
	 * 
	 * @param jahr Zu prüfendes Jahr
	 * @return Ist jahr ein Schaltjahr
	 */
	public static boolean istSchaltjahr(int jahr) {
		boolean result = false;
		if (jahr % 4 == 0) {
			result = true;
			// Hier sollte korrekterweise != statt == stehen
			if (jahr % 400 == 0)
				if (jahr % 100 == 0)
					result = false;
		}
		return result;
	}
}
