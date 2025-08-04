import matplotlib.pyplot as plot
import matplotlib.animation as animation
import numpy

def f(x, y):
    #return np.sin(np.sqrt(x ** 2 + y ** 2)) #Beispiel zum Testen von Python
    #return x ** 4 - x * y #RÜ 2, Aufgabe 5
    #return 12 * x - x * np.sqrt(5*x) - 6 * np.sqrt(4*x) + 7 * y - 2 * y * (3 * y) ** (1/3) #RÜ 2, Aufgabe 5
    #return x**2 + y**2 #RÜ 2, Aufgabe 5
    #return 10 - np.sqrt(x) #RÜ 2, Aufgabe 6
    #return x**2 + y**2 #RÜ 2, Aufgabe 6
    #return 3*x + 2*x**2 + 4*y + y**2 - 2*x*y #Aufgabe "Konvexitaet"
    #return x**2 + 3*x*y + 2*y**2#Aufgabe "Konvexitaet"
    #return x**3 + y**3 - 3*x*y #Aufgabe "Kritische Punkte"
    #return -2*x*y - y + x**2 + 2*y**2 #Aufgabe "Gradientenverfahren"
    return -4*x - 2*y - x**2 + x**4 + 2*x*y + y**2 #Aufgabe "Gradientenverfahren Newtonverfahren"

#def g(x, y):
    #return x**2 #RÜ 2, Aufgabe 6
    #return x**3 + y #RÜ 2, Aufgabe 6

def rotate(angle):
    ax.view_init(azim=angle)

#Tools ->Prefeences -> IPython console -> Graphics -> Change "Inline " to "Qt5" # Zoomen mit RECHTER Maustaste!!!
x = numpy.linspace(-10, 10, 30)
y = numpy.linspace(-10, 10, 30)
X, Y = numpy.meshgrid(x, y)
Z = f(X, Y)
#Z2 = g(X, Y)
#Z3 = np.maximum(Z, Z2) #Z3 = np.minimum(Z, Z2)
####
ax = plot.axes(projection='3d')
ax.set_xlabel('x')
ax.set_ylabel('y')
ax.set_zlabel('f(x, y)')
ax.contour3D(X, Y, Z, 50, cmap='rainbow') #ax.plot_surface(X, Y, Z, cmap='coolwarm', antialiased=False) #ax.plot_wireframe(X, Y, Z)
#ax.contour3D(X, Y, Z2, 50, cmap='coolwarm')
#ax.plot_wireframe(X, Y, Z3)

fig = plot.figure()
ax = plot.axes(projection='3d')
ax.contour3D(X, Y, Z, 50, cmap='rainbow') #ax.plot_surface(X, Y, Z, cmap='coolwarm', antialiased=False) #ax.plot_wireframe(X, Y, Z)
rot_animation = animation.FuncAnimation(fig, rotate)#, frames=numpy.arange(0,362,2),interval=100
#rot_animation.save('rotation1.gif', dpi=80, writer='imagemagick')