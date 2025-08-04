import numpy as np
import matplotlib.pyplot as plt
from scipy.integrate import ode

import solvers


# ========================================================
# Simulates the mathematical pendulum in one dimension 
# with different numerical methods
# ========================================================

g, l = 1, 1                     # pendulum parameters

Tstart, Tend = 0, 4000          # integration interval
tspan  = [Tstart, Tend]

tmin, tmax = Tend - 50, Tend    # plotting interval

h = 0.02                        # step-size

q0, p0 = 1, 0			# initial data
y0 = np.array([q0, p0])

def qdot(t,p): return p
def pdot(t,q): return -(g/l)*np.sin(q)

def pendulum_ode(t,y): return np.array([y[1], -(g/l)*np.sin(y[0])]) 
def pendulum_jac(t,y): return np.array([[0,1],[-np.cos(y[0]), 0]])

tol_newton = 1e-6

def hamiltonian(y): return (0.5*y[:,1]**2 - np.cos(y[:,0]))

H0 = hamiltonian(y0.reshape((1,2)))     # compute initial Hamiltonian


# =================================
# Integrators
# =================================
integrators = ["Explicit Euler", "Implicit Euler", 
               "Symplectic Euler", "Midpoint rule", 
               "Trapezoidal rule", "Störmer-Verlet",
               "Runge's method", "BDF2", "Dopri5"]
	 	
	 	
# =================================
# Apply numerical integrators
# =================================

# Explicit Euler
tvec, yexpl, runtime = solvers.myodesolver(solvers.explEuler, pendulum_ode, tspan, y0, h)
print("Time elapsed for EE: ", runtime)

# Implicit Euler
tvec, yimpl, runtime = solvers.myodesolver(solvers.implEuler, pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton)
print("Time elapsed for IE: ", runtime)

# Symplectic Euler
tvec, ysymp, runtime = solvers.myodesolver(solvers.symplEuler, pendulum_ode, tspan, y0, h, qdot, pdot)
print("Time elapsed for SE: ", runtime)

# Implicit midpoint rule
tvec, yiMPR, runtime = solvers.myodesolver(solvers.impMPR, pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton)
print("Time elapsed for MPR:", runtime)

# Trapezoidal rule
tvec, ytrap, runtime = solvers.myodesolver(solvers.trapez, pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton)
print("Time elapsed for TR: ", runtime)

# Störmer-Verlet
tvec, ystover, runtime = solvers.myodesolver(solvers.stover, pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton)
print("Time elapsed for SV: ", runtime)

# Runge's method
tvec, yrunge, runtime = solvers.myodesolver(solvers.runge, pendulum_ode, tspan, y0, h)
print("Time elapsed for Run:", runtime)

# BDF2 method
tvec, ybdf2, runtime = solvers.myodesolver(solvers.bdf2, pendulum_ode, tspan, y0, h, pendulum_jac, tol_newton)
print("Time elapsed for BDF:", runtime)

# Reference solver (dopri5)
r = ode(pendulum_ode, pendulum_jac).set_integrator('dopri5',atol=1e-10,rtol=1e-10)
r.set_initial_value(y0, Tstart)
t1 = Tend
k = 0
y_ref = np.empty((len(tvec),2))
y_ref[0,:] = y0
while r.successful() and r.t < t1 and k<len(tvec)-1:
    k = k+1
    r.integrate(r.t+h)
    y_ref[k,:] = r.y.T


# =================================
# Plot angle
# =================================

ind = np.where(tvec>=tmin)[0][0]

plt.figure()
ax1 = dict()
for k in range(8):
    ax1[k+1] = plt.subplot(2,4,k+1)
    ax1[k+1].set_title(integrators[k])

def plot_yapp(yapp,k,lw=1):
    ax1[k].plot(tvec[ind:], yapp[ind:,0], linewidth=lw)
    
# Plot reference solution in each subplot
for k in range(8): plot_yapp(y_ref,k+1,lw=3)

# Plot the different approximations of the methods
plot_yapp(yexpl,1)
ax1[1].legend(['Reference','Approximation'])
plot_yapp(yimpl,2)
plot_yapp(ysymp,3)
plot_yapp(yiMPR,4)
plot_yapp(ytrap,5)
plot_yapp(ystover,6)
plot_yapp(yrunge,7)
plot_yapp(ybdf2,8)


# =================================
# Plot error in the Hamiltonian 
# =================================

plt.figure()
ax2 = dict()
for k in range(9):
    ax2[k+1] = plt.subplot(3,3,k+1)
    ax2[k+1].set_title(integrators[k])

def plot_Herr(yapp,k):
    ax2[k].plot(tvec[::200], hamiltonian(yapp[::200,:])-H0)
    
plot_Herr(yexpl,1)
plot_Herr(yimpl,2)
plot_Herr(ysymp,3)
plot_Herr(yiMPR,4)
plot_Herr(ytrap,5)
plot_Herr(ystover,6)
plot_Herr(yrunge,7)
plot_Herr(ybdf2,8)
plot_Herr(y_ref,9)

plt.show()

