import random

kapazitaet 250
items = []
anzahlItems = 250
random.seed(0)
for i in range(0, anzahlItems):
    items.append({"nutzen": random.randint(1, 20), "gewicht": random.randint(1, 10)})

for item in items:
    item["quotient"] = item["nutzen"] / item["gewicht"]    
sortedItems = sorted(items, key=lambda k: k["quotient"])
sortedItems.reverse()

benutzteKapazitaet = 0
erzeugterNutzen = 0
for item in sortedItems:
    if benutzteKapazitaet + item["gewicht"] <= kapazitaet:
        item["mitnehmen"] = "ja"
        benutzteKapazitaet += item["gewicht"]
        erzeugterNutzen += item["nutzen"]
    else:
        item["mitnehmen"] = "nein"
    
print(*sortedItems, sep="\n")
print(erzeugterNutzen)