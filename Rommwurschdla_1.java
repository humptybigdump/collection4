package edu.kit.aifb.prog1;

/**
 * @author Prog1-Team
 * @version 1.0
 */
public class Rommwurschdla {

    public static void main(String[] args) {
        Guadschai[] gutscheine = new Guadschai[2];
        for (int i = 0; i < gutscheine.length; i++)
            gutscheine[i] = new Guadschai();

        // Erzeugung diverser Instanzen
        Kaesspaetzle spaetzle = new Kaesspaetzle(3.99);
        Mauldascha mauldascha1 = new Mauldascha("Mauldascha1", 5.23);
        Mauldascha mauldascha2 = new Mauldascha("Mauldascha2", 2.99);
        Mauldascha mauldascha3 = new Mauldascha("Mauldascha3", 6.33);

        Veschbr[] mahlzeiten1 = { spaetzle, mauldascha1 };
        DesKoMerGinstigerMacha[] mahlzeiten2 = { mauldascha2, mauldascha3 };

        // Reduzierung einer Instanz von Mauldascha
        System.out.println(mauldascha1);
        mauldascha1.reduzieren(gutscheine[0]);
        System.out.println(mauldascha1 + "\n");

        // Abruf einer Referenz des Schwab_O_Mat
        Schwab_O_Mat som = Schwab_O_Mat.getInstance();

        // Erneutes Reduzieren von mauldascha1 und spaetzle
        som.reduzieren(gutscheine[1], mahlzeiten1);
        System.out.println(mahlzeiten1[0]);
        System.out.println(mahlzeiten1[1] + "\n");

        // Preise von mauldascha 2 und 3 vor der Reduzierung
        for (DesKoMerGinstigerMacha v : mahlzeiten2)
            System.out.println(v);
        System.out.println();

        // Reduzieren mit bereits verbrauchtem Gutschein
        Schwab_O_Mat.getInstance().reduzieren(gutscheine[1], mahlzeiten2);

        // Ausgabe der Preise nach der Reduzierung mit bereits verbrauchtem Gutschein
        for (DesKoMerGinstigerMacha v : mahlzeiten2)
            System.out.println(v);
        System.out.println();

        // Reduzieren mit neuem Gutschein
        Schwab_O_Mat.getInstance().reduzieren(new Guadschai(), mahlzeiten2);

        // Ausgabe nach der Reduzierung mit neuem Gutschein
        for (DesKoMerGinstigerMacha v : mahlzeiten2)
            System.out.println(v);
    }
}
