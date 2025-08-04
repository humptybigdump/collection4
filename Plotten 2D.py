import matplotlib.pyplot as plot
import numpy

def f(x):
    #return 10*x - x**2 #Aufgabe "Konvexitaet"
    #return x**4 + 6*x**2 + 12 #Aufgabe "Konvexitaet"
    #return -x * np.cos(x) #Aufgabe "Liniensuche"
    #return -x**3 - 2*x + 2*x**2 + 0.25*x**4 #Aufgabe "Liniensuche"
    return x**4 + x**2#Aufgabe "Newtonverfahren"

#Tools ->Prefeences -> IPython console -> Graphics -> Change "Inline " to "Qt5" # Zoomen mit RECHTER Maustaste!!!
X = numpy.arange(0, 2.5, 0.1)
Z = f(X)

plot.xlabel('x')
plot.ylabel('f(x)')
plot.plot(X, Z)