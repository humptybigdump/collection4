# Wissenschaftliches Arbeiten und Schreiben
# Autor: Gabriel C. Rau

from matplotlib import pyplot as plt
import numpy as np
from scipy.optimize import fsolve

plt.xkcd()

plt.figure(figsize=[10,3])

def effort(x):
    return np.exp(0.3*x) - 1

def optimum(x):
    return np.exp(0.3*x) - 1 - 4*x

opt = fsolve(optimum, 13)

x = np.linspace(0, 20)

plt.plot(x,4*x, label='manuell')
plt.plot(x,effort(x), label='Programmierung')

plt.plot(opt, effort(opt), 'o')
plt.annotate('optimal', xy=(opt, effort(opt)), xytext=(6, 120),
            arrowprops=dict(facecolor='black', shrink=0.05))

plt.annotate('effizient', xy=(18, effort(18)), xytext=(10, 300),
            arrowprops=dict(facecolor='black', shrink=0.05))

plt.annotate('ineffizient', xy=(18, 4*18), xytext=(18, 0),
            arrowprops=dict(facecolor='black', shrink=0.05))

plt.xlabel('Aufwand oder Zeitverbrauch [Stunden]')
plt.ylabel('Geleistete Arbeit [Einheit]')

plt.legend()

plt.title('Warum soll ich programmieren lernen?')

plt.savefig('programming.png', dpi=300)
plt.savefig('programming.pdf')