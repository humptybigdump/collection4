import scipy.optimize as opt
import numpy

c = [-20, -50]
Q = [
[40, -18],
[-18, 10]
]
A = [
[1, 1],
[1, 4]
]
b = [6, 18]

def fct(x):
    return numpy.dot(c, x) + 0.5 * numpy.dot(x.T, numpy.dot(Q, x))

linear_constraint = opt.LinearConstraint(A, [-numpy.inf, -numpy.inf], b)
res = opt.minimize(fct, x0=[0,0], method='trust-constr', constraints=[linear_constraint])
print(res)