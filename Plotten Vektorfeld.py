import matplotlib.pyplot as plot
import sympy
import numpy

x,y = sympy.symbols('x y')

def grad(expr, x_arg, y_arg):
    grad = sympy.tensor.array.derive_by_array(expr, [x, y])
    return [grad[i].subs({x: x_arg, y: y_arg}) for i in range(0, len(grad))]

f = x*y**2

xrange = numpy.linspace(-3,3,15)
yrange = numpy.linspace(-3,3,15)
X,Y = numpy.meshgrid(xrange, yrange)

U = X
V = Y
for i in range(len(xrange)):
    for j in range(len(yrange)):
        x1 = X[i,j]
        y1 = Y[i,j]
        U[i,j] = grad(f, x1, y1)[0]
        V[i,j] = grad(f, x1, y1)[1]

plot.quiver(X,Y,U, V)