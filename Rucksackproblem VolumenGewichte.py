import pandas

def bestimmeGruppenItems(gruppe):
    gruppenItems = []
    for i in range(0, len(items)):
        if items[i]["Gruppe"] == gruppe:
            gruppenItems.append(items[i])
    return gruppenItems

def bestimmeMaximalmenge(gruppe):
    for i in range(0, len(maximalmengen)):
        if maximalmengen[i]["Gruppe"] == gruppe:
            return maximalmengen[i]["Maximalmenge"]
    
df1 = pandas.read_excel('Gewichte_Volumen.xlsx', sheet_name = "Daten")
df2 = pandas.read_excel('Gewichte_Volumen.xlsx', sheet_name = "Maximalmengen")
df3 = pandas.read_excel('Gewichte_Volumen.xlsx', sheet_name = "Kapazitaeten")

gewichtskapazitaet = df3.loc[0]["Kapazitaet"]
volumenkapazitaet = df3.loc[1]["Kapazitaet"]

items = []
for i in range(0, len(df1)):
    items.append({"Nutzen": df1.loc[i]["Nutzen"], "Gewicht": df1.loc[i]["Gewicht"], "Volumen": df1.loc[i]["Volumen"], "Gruppe": df1.loc[i]["Gruppe"], "Quotient": df1.loc[i]["Nutzen"] / max(df1.loc[i]["Gewicht"], df1.loc[i]["Volumen"] * gewichtskapazitaet / volumenkapazitaet )})

gruppen = []
maximalmengen = []
for i in range(0, len(df2)):
    gruppen.append(df2.loc[i]["Gruppe"])
    maximalmengen.append({"Gruppe": df2.loc[i]["Gruppe"], "Maximalmenge": df2.loc[i]["Maximalmenge"]})
    
benutztesGewicht = 0
benutztesVolumen = 0
erreichterNutzen = 0
for gruppe in gruppen:
    gruppenItems = bestimmeGruppenItems(gruppe)
    sortedGruppenItems = sorted(gruppenItems, key=lambda k: k["Quotient"])
    sortedGruppenItems.reverse()
    benutzteKapazitaet = 0
    gruppenMaximalmenge = bestimmeMaximalmenge(gruppe)
    for gruppenItem in sortedGruppenItems:
        moeglicheMitnahmemenge = gruppenMaximalmenge - benutzteKapazitaet
        if benutzteKapazitaet + moeglicheMitnahmemenge <= gruppenMaximalmenge and benutztesGewicht + moeglicheMitnahmemenge * gruppenItem["Gewicht"] <= gewichtskapazitaet and benutztesVolumen + moeglicheMitnahmemenge * gruppenItem["Volumen"] <= volumenkapazitaet:
            gruppenItem["mitnehmen"] = moeglicheMitnahmemenge
            benutzteKapazitaet += moeglicheMitnahmemenge
            benutztesGewicht += moeglicheMitnahmemenge * gruppenItem["Gewicht"]
            benutztesVolumen += moeglicheMitnahmemenge * gruppenItem["Volumen"]
            erreichterNutzen += moeglicheMitnahmemenge * gruppenItem["Nutzen"]
        else:
            gruppenItem["mitnehmen"] = 0

print(*items, sep="\n")
print(erreichterNutzen)