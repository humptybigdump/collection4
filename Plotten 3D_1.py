import matplotlib.pyplot as plot
import matplotlib.animation as animation
import numpy

def f(x, y):
    return -4*x - 2*y - x**2 + x**4 + 2*x*y + y**2

def rotate(angle):
    ax.view_init(azim=angle)

x = numpy.linspace(-10, 10, 30)
y = numpy.linspace(-10, 10, 30)
X, Y = numpy.meshgrid(x, y)
Z = f(X, Y)

ax = plot.axes(projection='3d')
ax.set_xlabel('x')
ax.set_ylabel('y')
ax.set_zlabel('f(x, y)')
ax.contour3D(X, Y, Z, 50, cmap='rainbow')

fig = plot.figure()
ax = plot.axes(projection='3d')
ax.contour3D(X, Y, Z, 50, cmap='rainbow')
rot_animation = animation.FuncAnimation(fig, rotate)
