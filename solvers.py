import numpy as np
import scipy.linalg as spla
import time


def myodesolver(method, odeFun, tspan, y0, h, *args):
    
    t = np.array(np.arange(tspan[0],tspan[1]+h,h))
    
    if t[-1]<tspan[1]:
        t = np.array([t, tspan[1]])               

    start = time.time()

    y = method(odeFun, t, y0, args)       

    end = time.time()

    return t, y.T, end-start


def explEuler(odeFun, t, y0, args):
    nsteps = len(t)

    y = np.empty((2,nsteps))
    y[:,0] = y0                                      # initial value

    for k in range(0,nsteps-1):
        hc = t[k+1]-t[k]                             
        y[:,k+1] = y[:,k] + hc * odeFun(t[k],y[:,k])
   
    return y    


def implEuler(odeFun, t, y0, args):
    # odeFun should be a function depending on t and y (in that order)

    nsteps = len(t)

    y = np.empty((2,nsteps))
    y[:,0] = y0                                      # initial value

    I = np.eye(len(y0))                             

    JacobianFun, tol = args
    
    for k in range(0,nsteps-1):
        tc = t[k+1]                                 
        hc = t[k+1] - t[k]

        K1 = y[:,k]                                  # initial guess Newton iteration
        K1old = K1 + 2*tol                           # initial old value, ensures at least one iteration
                        
        while np.linalg.norm(K1-K1old)>tol:
            K1old = K1
            F  = K1 - y[:,k] - hc*odeFun(tc,K1)
            DF = I - hc*JacobianFun(tc,K1)
            K1 = K1 - spla.solve(DF,F)               # solve linear system + update value

        y[:,k+1] = K1

    return y


def symplEuler(odeFun, t, y0, args):

    nsteps = len(t)

    y = np.empty((2,nsteps))
    y[:,0] = y0                                      # initial value

    qdot, pdot = args     # get function for dH(p,q)/dp   
                          # and -dH(p,q)/dq   

    # To construct the symplectic integrator, p is treated via the 
    # implicit Euler while q is treated by the explicit Euler method. 
    # As in the case of the pendulum the Hamiltonian is separable, 
    # H(p,q) = T(p) + V(q) we obtain an explicit integrator.

    for k in range(0,nsteps-1):
        hc = t[k+1] - t[k]
        
        pnew = y[1,k] + hc*pdot(t[k+1],y[0,k])
        qnew = y[0,k] + hc*qdot(t[k+1],pnew)
    
        y[:,k+1] = np.array([qnew, pnew])
        
    return y


def impMPR(odeFun, t, y0, args):
    # odeFun should be a function depending on t and y (in that order)

    nsteps = len(t)

    y = np.empty((2,nsteps))
    y[:,0] = y0                                      # initial value

    I = np.eye(len(y0))                              

    JacobianFun, tol = args

    for k in range(0,nsteps-1):
        tc = t[k+1]                                  
        hc = t[k+1] - t[k]

        K1 = y[:,k]                                  # initial guess Newton iteration
        K1old = y[:,k] + 2*tol                       # initial old value, ensures at least one iteration

        while np.linalg.norm(K1-K1old)>tol:
            K1old = K1
            F  = K1 - y[:,k] - hc*odeFun(tc,(K1+y[:,k])/2)
            DF = I - hc/2*JacobianFun(tc,(K1+y[:,k])/2)
            K1 = K1 - spla.solve(DF,F)               # solve linear system + update value

        y[:,k+1] = K1

    return y


def trapez(odeFun, t, y0, args):
    # odeFun should be a function depending on t and y (in that order)

    nsteps = len(t)

    y = np.empty((2,nsteps))
    y[:,0] = y0                                      # initial value

    I = np.eye(len(y0))                             

    JacobianFun, tol = args

    for k in range(0,nsteps-1):
        tc = t[k+1]                                 
        hc = t[k+1] - t[k]

        K1 = y[:,k]                                  # initial guess Newton iteration
        K1old = y[:,k] + 2*tol                       # initial old value, ensures at least one iteration
        
        while np.linalg.norm(K1-K1old)>tol:
            K1old = K1
            F  = K1 - y[:,k] - hc/2*odeFun(tc,K1) - hc/2*odeFun(tc,y[:,k])
            DF = I - hc/2*JacobianFun(tc,K1)
            K1 = K1 - spla.solve(DF,F)               # solve linear system + update value

        y[:,k+1] = K1

    return y


def stover(odeFun, t, y0, args):
    nsteps = len(t)

    y = np.empty((2,nsteps))
    y[:,0] = y0                                      # initial value

    for k in range(0,nsteps-1):
        tc = t[k+1]
        hc = t[k+1]-t[k]                           

        w = y[:,k]
        f = odeFun(tc,w)
        w[1] = w[1] + hc/2 * f[1]
        f = odeFun(tc,w)
        w[0] = y[0,k] + hc * f[0]
        f = odeFun(tc,w)
        w[1] = w[1] + hc/2 * f[1]
        
        y[:,k+1] = w
        
    return y    


def runge(odeFun, t, y0, args):
    nsteps = len(t)

    y = np.empty((2,nsteps))
    y[:,0] = y0                                      # initial value

    for k in range(0,nsteps-1):
        tc = t[k+1]
        hc = t[k+1]-t[k]                             
        y[:,k+1] = y[:,k] + hc * odeFun(t[k],y[:,k]+hc/2*odeFun(tc,y[:,k]))  
   
    return y   


def bdf2(odeFun, t, y0, args):
    nsteps = len(t)

    y = np.empty((2,nsteps))
    y[:,0] = y0                                      # initial value
    
    hc = t[1]-t[0]                                   # find first value using Runge's method
    y[:,1] = y0 + hc * odeFun(t[0], y[:,0] + hc/2*odeFun(t[1],y[:,0]))

    I = np.eye(len(y0))                            

    JacobianFun, tol = args
    
    for k in range(1,nsteps-1):  
        tc = t[k+1]
        hc = t[k+1] - t[k]

        K1 = y[:,k]                                  # initial guess Newton iteration
        K1old = y[:,k] + 2*tol                       # initial old value, ensures at least one iteration

        while np.linalg.norm(K1-K1old)>tol:
            K1old = K1
            F  = K1 - 4/3*y[:,k] + 1/3*y[:,k-1] - 2*hc/3*odeFun(tc,K1)
            DF = I - 2*hc/3*JacobianFun(tc,K1)
            K1 = K1 - spla.solve(DF,F)               # solve linear system + update value

        y[:,k+1] = K1        
            
    return y
    
    
