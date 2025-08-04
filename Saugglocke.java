package edu.kit.aifb.proksy.toilettenterror;

/**
 * @version 1.0
 * @author ProkSy-Team
 *
 */
public class Saugglocke {
	public void abflussReinigen(String name) {
	System.out.println(name + "\t hat sich die Saugglocke gesichert");
		try {
			Thread.sleep((int) (Math.random() * 1000));
		} catch (InterruptedException ie) {
		}
		System.out.println(name + "\t hat den Abfluss erfolgreich gereinigt");
	}
}
