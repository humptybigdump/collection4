### Beispiel eines R-Skripts zum Thema Regressionsanalyse

## Lade zunaechst die benoetigten Pakete (evtl. zuvor install.packages()!)
library(datarium)
library(corrplot)

###-----------------------------------------------------------------------------
## Besipielsdatensatz 
###-----------------------------------------------------------------------------


## 1. Schritt: Deskriptive Analyse

## Wir benutzen den Datensatz marketing aus dem Paket datarium
data(marketing)
str(marketing)
?marketing

## Der Datensatz besteht aus 4 numerischen Variablen. Es liegen 200 
## Beobachtungen vor. Ein Blick in die Hilfe laesst uns erkennen, dass der
## Datensatz das Werbebudget in drei verschiedenen Medien angibt (jeweils
## in Tausend Dollar). Es handelt sich um Youtube, Facebook und Zeitung. 
## Die vierte Variable gibt die Anzahl der Verkaeufe an. Um welches Unternehmen
## oder Produkt es sich handelt ist unbekannt. 
## Mittels der Regressionsanalyse wollen wir den Einfluss der verschiedenen 
## Werbemedien auf die Anzahl der Verkaeufe analysieren. Sales ist also 
## unsere Zielvariable, die anderen drei Variablen sind die Einflussvariablen.

any(is.na(marketing))
## Es existieren keine fehlenden Werte. Zudem scheinen alle vier Variablen
## interessant genug, um sie in der Regressionsanalyse zu verwenden. Der
## Datensatz muss also nicht bereinigt werden. 

hist(marketing$youtube)
hist(marketing$facebook)
hist(marketing$newspaper)
hist(marketing$sales)
boxplot(marketing[,-4], main = "Boxplots der Werbebudgets")

## Die Boxplots zeigen recht deutlich, dass im Datensatz das meiste Werbebudget
## in die Plattform Youtoube fliesst. Facebook und Zeitung bewegen sich
## in etwa in den selben Sphaeren, wenn auch teilweise etwas zugunsten der 
## Zeitung. Die Histogramme zeigen die genauen Haeufigkeitsverteilungen 
## der Variablen. Die sales besitzen eine halbwegs symmetrische Verteilung. 

colMeans(marketing)

## Die Mittelwerte bestaetigen den Eindruck der Boxplots

## Die Varianzen koennen folgendermassen berechnet werden:
var(marketing$youtube)
var(marketing$facebook)
var(marketing$newspaper)
var(marketing$sales)

## Wie in den Boxplots schon gesehen, hat youtoube die groesste Streuung, 
## und Newspaper noch etwas mehr als facebook.

corrplot(cor(marketing))

## Anhand eines Korrelationsplot laesst sich schon erahnen welche Medien 
## einen grossen Einfluss auf die Verkaeufe besitzen. Die Reihenfolge
## scheint hier youtube - facebook - newspaper. Vorsicht: Das ist aber kein
## Nachweis eines tatsaechlichen signifikanten Einflusses, sondern lediglich 
## ein Werkzeug zur Beschreibung(!) der Daten und deren Abhaengigkeitsstrukturen.

###-----------------------------------------------------------------------------

## 2. Schritt: Regressionsanalyse

## Ein simples lineares Modell kann mit dem Befehl lm() an die Daten angepasst
## werden.
model <- lm(sales ~ youtube + facebook + newspaper, data = marketing)

## Der erste Input in lm() ist eine Formel und zwar von der Form:
## Zielvariable ~ Einflussvariablen. 
## Wenn man nur die Variablennamen benutzt, muss im Argument data noch der be-
## treffende Datensatz angegeben werden. 
## In diesem Fall haben wir noch ein simples lineares Modell mit drei Einfluss-
## faktoren benutzt, die additiv mit "+" zusammengesetzt sind. Insbesondere
## sind hier noch keine Interaktionseffekte oder polynomialen Effekte hoeherer
## Ordnung benutzt worden.

## Um sich die Eigenschaften des angepassten Modells anzuschauen, kann die 
## Funktion summary benutzt werden
summary(model)

## Hier sehen wir die Quantile der Residuen (Fehler), sowie eine 
## Tabelle mit den Einflussfaktoren. Die Spalte Estimate gibt den geschaetzten
## Koeffizienten des Faktors im Modell an, mit Std.Error ist der Standardfehler
## bezeichnet und mit t value der Wert der Teststatistik bei Anwendung eines
## t-Tests. Dahinter steht der p-Wert des t-Tests. 
## In R wurde hier also intern ein Test durchgefuehrt, ob die betreffenden 
## Variablen einen signifkanten Einfluss auf die Zielvariable haben.
## Dabei sieht man: Fuehrt man die Tests zum Niveau 5% durch, haben youtube und
## facebook einen signifikanten Einfluss auf die Verkaeufe, fuer die Zeitung
## konnte dies hingegen nicht nachgewiesen werden (da p-Wert < 0.05). 
## Die Internetmedien scheinen also eine groessere Werbereichweite zu haben.
## Die beiden Koeffizienten der signifikanten Variablen sind positiv. Sie
## sind nun so zu interpretieren: Fuer jede Steigerung des Youtube-Budgets
## um eine Einheit, steigen die sales um 0.04 (analog dazu Interpretation 
## Facebook).
## Unter der Tabelle sind noch die Werte vom R^2 und adjustierten R^2 angegeben.
## Das sind zwei Modellbewertungskriterien, die aussagen, wie gut das gewaehlte
## Modell ist. Das R^2 gibt an, dass hier 89 Prozent der Varianz der Ziel-
## variable durch die Einflussvariablen erklaert wurde. Maximal ist somit
## ein Wert von 1 annehmbar, minimal 0. Die adjustierte Version bewirkt gering-
## fuegige Abweichungen, die eine hoehere Anzahl an Parametern bestraft.

## Es sollte sich somit auf das adjustierte R^2 konzentriert werden. 
## 0.89 ist hier ein guter Wert. Das Modell scheint recht plausibel zu sein.


## Um das Modell weiterhin zu bewerten, kann man sich noch verschiedene Plots
## anschauen:
plot(model, which = 1)
plot(model, which = 2)

## Der erste Plot zeigt die Residuen gegen die angepassten Werte. Bei einem 
## guten Modell sollten die Punkte hier zufaellig um die 0-Linie schwanken.
## Das ist hier nicht ganz der Fall.
## Anhand der roten Linie kann man erkennen, dass es noch etwas Struktur in 
## den Residuen gibt, welche noch nicht erklaert wurde.
## Der zweite Plot zeigt, ob die Residuen einer Normalverteilung folgen.
## Tuen sie dies, so sollten die Punkte um die eingezeichnete Diagonale
## schwanken. Hier enfernen sich die Punkte an den Raendern. Die NV-Annahme
## ist somit nicht unbedingt gerechtfertigt.

## Durch diese Plots haben wir erkannt, dass unser Modell noch nicht optimal
## ist. Wir versuchen im naechsten Schritt nun ein reduziertes Modell ohne
## die Variable newspaper. Wir hatten ja festgestellt, dass diese keinen 
## signifikanten Einfluss auf die Verkauefe hat.

model2 <- lm(sales ~ youtube + facebook, data = marketing)
summary(model2)

## Wir sehen: Die signifikanten Einfluesse bleiben. Unser adjustiertes R^2 ist
## auch weiterhin gut.

plot(model2, which = 1)
plot(model2, which = 2)
## Die Plots hingegen weisen immer noch die gleichen Probleme auf.

## Wir sollten unser Modell also weiter optimieren. Da sowohl youtube als auch 
## Facebook Internet-Medien sind ist es denkbar, dass ihre Wechselwirkung
## auf die Anzahl der Verkaeufe einen Einfluss hat.


model3 <- lm(sales ~ youtube + facebook + youtube:facebook, data = marketing)

## Wechselwirkungen nimmt man in die Formel in lm() durch einen : zwischen
## den betreffenden Variablen auf.

summary(model3)
## Wir sehen: Die Wechselwirkung hat einen signifikanten Einfluss auf die
## Anzahl der Verkauefe z.N. 5%. Das adjustierte R^2 ist nochmal deutlich 
## gestiegen und hat einen enorm guten Wert angenommen. Das Modell scheint
## somit sehr gut zu sein und erklaert nahezu saemtliche Information der
## Zielvariable.

plot(model3, which = 1)
plot(model3, which = 2)
## Auch die Residualplots sehen nun besser aus. Die Residuen schwanken im ersten
## Plot zufaellig um Die Nulllinie. Nur an den Raendern sind noch vereinzelte
## Abweichungen zu erkennen. Rechts im Plot scheint noch etwas Struktur
## vorhanden, da die Werte abfallen. Auch der QQ-Plot sieht besser aus, aber an
## den Raendern noch etwas schwer.


## Um die letzte kleinen Abhaengigkeiten zu erklaeren, waere es eine Idee 
## quadratische Terme mitaufzunehmen. Aber fuer welche Variable(n)? Dazu betrachte
## folgende Plots:
plot(marketing$youtube, marketing$sales, main = "Streudiagramm Sales-Youtube")
plot(marketing$sales, marketing$facebook, main = "Streudiagramm Sales-Facebook")

## Zwischen sales und youtube kann man im Plot recht deutlich einen moeglichen
## quadratischen Effekt vermuten (man stelle sich eine Exponentialfunktion
## durch die Punktemenge vor). Der Zusammenhang zwischen facebook und sales
## scheint linear zu sein. Quadratische Effekte sind nicht zu vermuten.

## Somit nehmen wir noch den quadratischen Effekt von Youtube mit auf. 
## Und zwar folgendermassen:

youtube2 <- (marketing$youtube)^2
model4 <- lm(sales ~ youtube + facebook + youtube:facebook + youtube2, 
             data = marketing)

summary(model4)
## Alle Einflussfaktoren sind signifikant. Alle Koeffizienten sind positiv, d.h.
## jede Erhoehung des Werts der Variable hat einen positiven Einfluss auf die
## sales. Einzig der Koeffizient des quadratischen Effekts ist negativ. 
## Das ist so zu interpretieren: Ein geringes Werbebudget bei Youtube 
## bewirkt schon eine enorme Erhoehung der sales. Bei weiterer Erhoehung des 
## Budgets erhoeht sich auch weiterhin die Anzahl Verkaeufe, aber nicht mehr so
## drastisch wie zuvor (Kurve flacht langsam ab -> negativer quadr. Effekt).

plot(model4, which = 1)
plot(model4, which = 2)
## Bei unseren Residual Plots gibt es nichts mehr zu meckern. Im ersten Plot
## ist keinerlei Struktur mehr erkennbar. Die Resiuden schwanken zufaellig um 0
## (siehe auch rote Linie!). Auch der QQ-Plot sieht jetzt sehr gut aus. 
## NV-Annahme vollauf gerechtfertigt.

## Wir haben nun also unser Modell optimiert.

##------------------------------------------------------------------------------

## Statt adj. R^2 kann auch Test- and Train Variante mit dem MSE benutzt werden:
## Vorsicht: Hier auf Overfitting aufpassen. Dazu ein paar Beispiele:

set.seed(33)
n <- nrow(marketing)

## Ziehe zufaellig Beobachtungen des Datensatzes, die als Trainingsdaten
## benutzt werden (hier Anteil 80%):
train <- sample(1:n, size = 0.8 * n, replace = FALSE)
trainData <- marketing[train,] 
testData <- marketing[-train,]

## Anpassung verschiedener Modelle auf Trainingsdaten mit immer weiter 
## steigender Parameterzahl:
model5 <- lm(sales ~ youtube + facebook, data = trainData)
model6 <- lm(sales ~ youtube + facebook + youtube:facebook, 
             data = trainData)
model7 <- lm(sales ~ youtube + facebook + youtube:facebook + I(youtube^2), 
             data = trainData)
model8 <- lm(sales ~ youtube + facebook + newspaper + youtube:facebook + 
               I(youtube^2) + I(newspaper^2) + I(facebook^2) +
               I(newspaper^3) + I(facebook^3), data = trainData)
model9 <- lm(sales ~ youtube + facebook + newspaper + youtube:facebook + 
               I(youtube^2) + I(newspaper^2) + I(facebook^2) +
               I(newspaper^3) + I(facebook^3) + I(newspaper^4) + 
               I(facebook^4) + I(newspaper^5) + I(newspaper^6) +
               I(facebook^6) + I(newspaper^7) + I(facebook^7) +
               I(newspaper^8) + I(facebook^8), data = trainData)

## Berechnung MSE:
fitTest5 <- predict(model5, newdata = testData)
fitTest6 <- predict(model6, newdata = testData)
fitTest7 <- predict(model7, newdata = testData)
fitTest8 <- predict(model8, newdata = testData)
fitTest9 <- predict(model9, newdata = testData)


MSETest5 <- mean((testData$sales - fitTest5)^2)
MSETrain5 <- mean((trainData$sales - model5$fitted.values)^2)
MSETest6 <- mean((testData$sales - fitTest6)^2)
MSETrain6 <- mean((trainData$sales - model6$fitted.values)^2)
MSETest7 <- mean((testData$sales - fitTest7)^2)
MSETrain7 <- mean((trainData$sales - model7$fitted.values)^2)
MSETest8 <- mean((testData$sales - fitTest8)^2)
MSETrain8 <- mean((trainData$sales - model8$fitted.values)^2)
MSETest9 <- mean((testData$sales - fitTest9)^2)
MSETrain9 <- mean((trainData$sales - model9$fitted.values)^2)


plot(c(5,6,7,8,9), c(MSETrain5, MSETrain6, MSETrain7, MSETrain8, MSETrain9), 
     type = "l", ylab = "MSE", lty = 2, col = "blue", xlab = "Modell")
lines(c(5,6,7,8,9), c(MSETest5, MSETest6, MSETest7, MSETest8, MSETest9), 
      lty = 3, col = "red")

legend("topright", legend = c("Train-MSE", "Test-MSE"),
       lty = c(2, 3), col = c("blue", "red"))

## Test-MSE fue hoch-parametrisierte Modelle 7 und 8 schlechter als für Modell
## 5, das mit deutlich weniger Parametern auskommt.
