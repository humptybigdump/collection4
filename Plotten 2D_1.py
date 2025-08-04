import matplotlib.pyplot as plot
import numpy

def f(x):
    return x**4 + x**2

X = numpy.arange(0, 2.5, 0.1)
Z = f(X)

plot.xlabel('x')
plot.ylabel('f(x)')
plot.plot(X, Z)