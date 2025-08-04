package edu.kit.aifb.prog1;

/**
 * @author Prog1-Team
 * @version 1.0
 */
public final class Schwab_O_Mat {
    private static Schwab_O_Mat maschine;

    static {
        maschine = new Schwab_O_Mat();
        System.out.println("Der Schwab-O-Mat steht Ihnen zu Diensten \n");
    }

    private Schwab_O_Mat() {
    }

    /**
     * Liefert eine Referenz auf das Schwab_O_Mat-Objekt
     * 
     * @return Referenz auf die Instanz
     */
    public static Schwab_O_Mat getInstance() {
        return maschine;
    }

    /**
     * Methode akzeptiert eine variable Anzahl an Objekten von Veschbr, bei welchen
     * versucht wird, diese mithilfe eines Gutscheins zu reduzieren. Dabei wird für
     * jedes Produkt separat geprüft, ob dieses reduzierbar ist.
     * 
     * @param gutschein Einzulesender Gutschein
     * @param produkte  Produkte, auf welche Gutschein angewandt werden soll
     */
    public void reduzieren(Guadschai gutschein, Veschbr... produkte) {
        for (Veschbr v : produkte) {
            if (v instanceof DesKoMerGinstigerMacha)
                ((DesKoMerGinstigerMacha) v).reduzieren(gutschein);
        }
        gutschein.einloesen();
    }

    /**
     * Methode akzeptiert eine variable Anzahl an Objekten von Verguenschdigbar,
     * welche mit dem Gutschein reduziert werden. Eine Prüfung, ob ein Objekt
     * reduzierbar ist, kann ausbleiben.
     * 
     * @param gutschein Einzulesender Gutschein
     * @param produkte  Produkte, auf welche Gutschein angewandt werden soll
     */
    public void reduzieren(Guadschai gutschein, DesKoMerGinstigerMacha... produkte) {
        for (DesKoMerGinstigerMacha v : produkte)
            v.reduzieren(gutschein);
        gutschein.einloesen();
    }

}
