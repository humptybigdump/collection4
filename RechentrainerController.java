package edu.kit.aifb.proksy.rechenspiel.controller;

import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;

import edu.kit.aifb.proksy.rechenspiel.view.*;

public class RechentrainerController {

	public UeberpruefenButtonListener createUeberpruefenButtonListener() {
		return new UeberpruefenButtonListener();
	}

	/**
	 * Innere Klasse zur Eregnisbehandlung des ueberpruefenButton
	 * 
	 * @author ProkSy-Team
	 * @version 1.0
	 * 
	 */
	class UeberpruefenButtonListener implements ActionListener {
		@Override
		public void actionPerformed(ActionEvent e) {
			ueberpruefen();
		}
	}

	/**
	 * Diese Methode erzeugt eine neue Rechenaufgabe und stellt sie dar. Der
	 * Zahlenraum ist abhängig von der gewählten Schwierigkeit
	 * 
	 */
	public void neueRechenaufgabe() {
		// Programmcode einfügen
	}

	/**
	 * Diese Methode überprüft die Rechenaufgabe und stellt das Feedback dar.
	 * 
	 */
	public void ueberpruefen() {
		// Programmcode einfügen
	}

}
