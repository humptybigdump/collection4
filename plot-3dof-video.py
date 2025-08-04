"""
This script was written for the course "Robotik I: Einführung in die Robotik" by Fabian Paus

Consider a planar 3-DoF robot with three rotational joints and links with the length 1.

TODO: Adapt to 3-DoF robot

This robot has a 3-D configuration space C
theta = (theta_1, theta_2, theta_3)

And a 2-D workspace W subset of R^2
p = (x, y)

The forward kinematics f(theta) = (x, y) are as follows:
x = cos (theta_1) + cos (theta_1 + theta_2) + cos (theta_1 + theta_2 + theta_3)
y = sin (theta_1) + sin (theta_1 + theta_2) + sin (theta_1 + theta_2 + theta_3)

We are interested in finding solutions for the inverse kinematic problem:
Given a goal point p_goal = (x_goal, y_goal),
what are the configurations theta for which f(theta) = (x_goal, y_goal)?

In order to visualize 2-D error heatmaps, we assume that the third joint theta_3
will be optimized separately. This way we can simplify the error computation.
Only the error for (theta_1, theta_2) combinations are plotted. This corresponds
to the minimal error for these two joint angles given the optimal theta_3 value.

We plot the error functions as 2-D heatmaps and draw contour lines for solution spaces.

The following can be seen:
- There can be separate 1-dimensional solution spaces (indicated by black contour lines)
- There can be one connected 1-dimensional solution space
- There can be a singular solution (extended arm)
- There can be no solutions (outside the workspace)
"""

import numpy as np
import matplotlib.pyplot as plt
import os

def multiple_formatter(denominator=2, number=np.pi, latex='\pi'):
    def gcd(a, b):
        while b:
            a, b = b, a%b
        return a
    def _multiple_formatter(x, pos):
        den = denominator
        num = np.int(np.rint(den*x/number))
        com = gcd(num,den)
        (num,den) = (int(num/com),int(den/com))
        if den==1:
            if num==0:
                return r'$0$'
            if num==1:
                return r'$%s$'%latex
            elif num==-1:
                return r'$-%s$'%latex
            else:
                return r'$%s%s$'%(num,latex)
        else:
            if num==1:
                return r'$\frac{%s}{%s}$'%(latex,den)
            elif num==-1:
                return r'$\frac{-%s}{%s}$'%(latex,den)
            else:
                return r'$\frac{%s%s}{%s}$'%(num,latex,den)
    return _multiple_formatter

class Multiple:
    def __init__(self, denominator=2, number=np.pi, latex='\\pi'):
        self.denominator = denominator
        self.number = number
        self.latex = latex

    def locator(self):
        return plt.MultipleLocator(self.number / self.denominator)

    def formatter(self):
        return plt.FuncFormatter(multiple_formatter(self.denominator, self.number, self.latex))

plot_path = "video-3dof"

try:
    if not os.path.isdir(plot_path):
        os.mkdir(plot_path)
        print("Successfully created the directory %s " % plot_path)
except OSError:
    print ("Creation of the directory %s failed" % plot_path)


theta_1 = np.linspace(-1.0, 2.0*np.pi+1, num=1000)
theta_2 = np.linspace(-1.0, 2.0*np.pi+1, num=1000)

theta_1v, theta_2v = np.meshgrid(theta_1, theta_2)

x = np.cos(theta_1v) + np.cos(theta_1v + theta_2v)
y = np.sin(theta_1v) + np.sin(theta_1v + theta_2v)

x_goal = 0
y_goal_max = 3.5
index_max = 1000
for index in range(-1, index_max + 1):
    y_goal = y_goal_max * index / index_max

    error = np.sqrt((x - x_goal)**2 + (y - y_goal)**2) - 1

    # The gradient is calculated sparsely so that we can draw the arrows
    #nth = 50
    #gradient = np.gradient(-np.abs(error[::nth, ::nth]))

    plt.clf()
    ax = plt.gca()
    ax.set_aspect('equal', 'box')

    # Use multiples of pi for axis values
    ax.xaxis.set_major_locator(plt.MultipleLocator(np.pi / 2))
    ax.xaxis.set_minor_locator(plt.MultipleLocator(np.pi / 4))
    ax.xaxis.set_major_formatter(plt.FuncFormatter(multiple_formatter()))
    # ax.xaxis.set_minor_formatter(plt.FuncFormatter(multiple_formatter()))
    ax.yaxis.set_major_locator(plt.MultipleLocator(np.pi / 2))
    ax.yaxis.set_minor_locator(plt.MultipleLocator(np.pi / 2))
    ax.yaxis.set_major_formatter(plt.FuncFormatter(multiple_formatter()))
    # ax.yaxis.set_minor_formatter(plt.FuncFormatter(multiple_formatter()))
    plt.title("y = {:0.4f}".format(y_goal))
    plt.tight_layout()

    # We draw a heat map of the absolute error
    C = plt.pcolormesh(theta_1, theta_2, np.abs(error), cmap='OrRd', vmin=0.0, vmax=1.5)
    # And the contour on the error (can be negative)
    h = plt.contour(theta_1,theta_2,error,[0], cmap='hot')
    # Add lines to demonstrate the periodic nature of joint angles
    a = [0, 0]
    b = [-1, 2 * np.pi + 1]
    c = [2 * np.pi, 2 * np.pi]
    plt.plot(a, b, "k--",c="yellow")
    plt.plot(b, a, "k--",c="yellow")
    plt.plot(c, b, "k--",c="yellow")
    plt.plot(b, c, "k--",c="yellow")

    ax = plt.gca()
    ax.set_aspect('equal', 'box')

    #plt.tight_layout()
    #plt.savefig(plot_path + "/error-{:0.1f}.png".format(y_goal), dpi=300, bbox_inches='tight')

    # Add a color bar
    plt.colorbar(C)
    plt.tight_layout()
    plt.savefig(plot_path + "/cb-error-{:04d}.png".format(index), dpi=300, bbox_inches='tight')

    # Add a sparse gradient field pointing towards error = 0, i.e. solutions
    #plt.quiver(theta_1v[::nth, ::nth], theta_2v[::nth, ::nth], gradient[1], gradient[0])
    #plt.savefig(plot_path + "/vec-error-{:0.1f}.png".format(y_goal), dpi=300, bbox_inches='tight')
