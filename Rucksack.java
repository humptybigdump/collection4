package edu.kit.aifb.proksy.maiwanderung;

/**
 * Klasse modelliert jeweils einen Rucksack, der Platz für eine Einheit einer
 * Unterklasse von Proviant besitzt. Für die Aufgabe muss nur diese Klasse inkl.
 * Methoden angepasst werden.
 * 
 * Klasse enthält zugleich die main-Methode.
 * 
 * @author Lukas Struppek
 * @version 1.0
 *
 */
public class Rucksack {

	Proviant inhalt = null;

	public boolean isEmpty() {
		return (inhalt == null);
	}

	public Object getInhalt() {
		return inhalt;
	}

	public void packen(Proviant inhalt) {
		this.inhalt = inhalt;
	}

	public Proviant verzehren() {
		Proviant result = inhalt;
		inhalt = null;
		return result;
	}

	public static String wasIstDrin(Rucksack rucksack) {
		return rucksack.getInhalt().getClass().getName();
	}

	public static void main(String[] unwichtigeArgumente) {
		Rucksack rucksack1 = new Rucksack();
		rucksack1.packen(new Bier("Wiwi-Braeu"));
		System.out.println("Inhalt von Rucksack 1 vernichtet: " + rucksack1.verzehren());
		if (rucksack1.isEmpty())
			System.out.println("Rucksack 1 ist leer und kann neu befuellt werden");
		rucksack1.packen(new Bier("Maurersekt"));
		System.out.println("Inhalt von Rucksack 1: " + rucksack1.getInhalt() + "\n");
		
		Rucksack rucksack2 = new Rucksack();
		rucksack2.packen(new Grillkaese("Schafskaese"));
		System.out.println("Inhalt von Rucksack 2: " + Rucksack.wasIstDrin(rucksack2));
		rucksack2.packen(new Bratwurst("Schlesische Landbratwurst"));
		System.out.println("Inhalt von Rucksack 2 vernichtet: " + rucksack2.verzehren() + "\n");
		
		Rucksack rucksack3 = new Rucksack();
		rucksack3.packen(new Bratwurst("Waadtlaender Bratwurst"));
		System.out.println("Inhalt von Rucksack 3: " + Rucksack.wasIstDrin(rucksack3));
	}
}