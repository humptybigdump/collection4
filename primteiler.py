def primzahlen(n):
    '''
    Liste alle Primzahlen bis zu einer bestimmten Zahl auf.
    @param n: Obergrenze, bis zu der alle Primzahlen berechnet werden sollen
    @return: Liste aller Primzahlen größer gleich n 
    '''
    ergebnis = []
    for i in range(2, n+1):
        primzahl = True
        # Hier wird geprüft, ob es eine kleiner Zahl größer gleich 2 gibt,
        # die unsere aktuelle Zahl teilt -> ja: aktuelle Zahl ist keine Primzahl 
        #                                -> nein: aktuelle Zahl ist Primzahl
        for j in range(2, i):
            if i % j == 0:
                primzahl = False
                break
        if primzahl:
            ergebnis.append(i)
            
    return ergebnis
