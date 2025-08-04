# -*- coding: utf-8 -*-
"""
@author: Frank Rhein, KIT (MVM)

Einfache Umsetzung einer 2D (Zeta-Potential & Agglomeratvolumen) Monte-Carlo 
Simulation. Die Population und alle relevanten Funktionen sind ein der Klasse 
population_MC enthalten.

Ganz unten, nach --if __name__ == '__main__':-- Wird eine beispielhafte 
Berechnung durchgeführt. Die Klasse kann aber auch in anderen Skripten geladen
und verwendet werden.
"""
import numpy as np
import math
from numba import jit
from scipy.stats import norm
import plotter.plotter as pt
from plotter.KIT_cmap import c_KIT_green, c_KIT_red, c_KIT_blue, c_KIT_orange, c_KIT_purple,  KIT_black_green_white
import matplotlib.pyplot as plt
import seaborn as sns

class population_MC():
    
    def __init__(self):
        
        ## GENERAL
        self.NS = int(1e5)                                                      # Number of primary particles
        self.X50_0 = 1e-6                                                       # Mean diameter initial distribution
        self.V50_0 = math.pi*self.X50_0**3/6
        self.SIG_V = self.V50_0/10                                              # Standard deviation initial distribution
        self.ZET50_0 = 15*1e-3
        self.SIG_ZET = 10*1e-3
        self.BETA_0 = 1e-17
        self.SEED = 1
        self.t_A = 600
        self.t_SAVE = np.arange(0,1.1,0.1)*self.t_A
        self.X_SAVE = np.zeros((len(self.t_SAVE),2,self.NS))
        self.NEXT_T_SAVE = 1
        
        ## CALCULATION MATRICES / ARRAYS
        self.X0 = np.array([norm.rvs(loc=self.V50_0, scale=self.SIG_V, size=self.NS),
                            norm.rvs(loc=self.ZET50_0, scale=self.SIG_ZET, size=self.NS)])
        self.X_SAVE[0,:,:] = np.copy(self.X0)
        self.X = np.copy(self.X0)
        self.t = np.array([0])
        self.M0 = np.array([self.NS])
        
        ## CALCULATE CONTROL VOLUME
        self.V0 = np.sum(self.X[0,:]) # Total volume        
        self.CV = 0.001e-2 # 0.001 vol% = V0/V_C
        self.V_C = self.V0/self.CV
    
    def solve_MC(self,t=None):
        
        while self.t[-1] < self.t_A:
            
            # Aggregate
            self.X, idx2 = aggregate_jit(self.X)
            # Delete idx2 if idx2 is not -1 (no aggregation took place)
            if idx2 != -1: self.X = np.delete(self.X,idx2,1)
            # Save other variables
            self.t = np.append(self.t,self.t[-1]+self.inter_time_event())
            self.M0 = np.append(self.M0,len(self.X[0,:]))
            
            # Is the next save-timestep passed? -> Then save
            if self.t_SAVE[self.NEXT_T_SAVE] <= self.t[-1]:
                
                # Print
                print('Current calculation time: ', self.t[-1], ' s')
                
                # Correct actual values
                self.t_SAVE[self.NEXT_T_SAVE] = self.t[-1]
                # Save N
                self.X_SAVE[self.NEXT_T_SAVE,:,:len(self.X[0,:])]=self.X
                
                # Set control index 1 up (if it does not exceed length of T_SAVE)
                if self.NEXT_T_SAVE != len(self.t_SAVE):
                    self.NEXT_T_SAVE += 1
                
    def aggregate(self):
        
        # Temporaty copy of current particle state array
        #X_tmp = self.N[-1,:]
        X_tmp = self.X
        
        # Create probability array for random.choice (to set -1 values to 0)
        p = np.ones(len(X_tmp))
        p[X_tmp == -1] = 0
        p = p/np.sum(p)        

        # Choose two non-identical aggregation partner indices
        idx = np.random.choice(len(X_tmp),size=(2),replace=False, p=p)
        
        # Add volume and assign new diameter to first on, set second one to -1
        X_tmp[idx[0]] = (X_tmp[idx[0]]**3+X_tmp[idx[1]]**3)**(1/3)
        X_tmp[idx[1]] = -1
        
        self.X = X_tmp
        self.t += self.inter_time_event()
        
    def aggregate_N_times(self,num):
        
        for i in range(num):
            self.X = aggregate_jit(self.X)
            self.t = np.append(self.t,self.t[-1]+self.inter_time_event())
            self.M0 = np.append(self.M0,len(self.X))
                    
    def inter_time_event(self,t=-1):
        
        return self.V_C/(self.BETA_0*len(self.X[0,:])**2)
            
    def plot_dist(self,t=-1,close=False, ax=None):
        
        if close: plt.close('all')
        if ax is None: 
            fig=plt.figure()
            ax=fig.add_subplot(1,1,1)
            
        else:
            fig=None
                
        ax = sns.histplot(x=self.X_SAVE[t,0,:],y=self.X_SAVE[t,1,:]*1e3,ax=ax,color=c_KIT_green)
        
        ax.set_ylabel("Zeta Potential $\zeta$ / mV")
        ax.set_xlabel("Agglomeratvolumen $V_A$ / $\mathrm{m^3}$")
        tmp=int(round(self.t_SAVE[t]))
        ax.text(0.05,0.02,f'$t={tmp}$s',transform=ax.transAxes,horizontalalignment='left',verticalalignment='bottom',
                bbox=dict(alpha=0.8,facecolor='w', edgecolor='none',pad=1.2),size='x-large')
    
        plt.tight_layout()
        ax.grid(False) 
        
        return ax, fig
    
@jit(nopython=True)
def aggregate_jit(X_t): 

    # Choose first index 
    idx1 = np.random.randint(len(X_t[0,:]))
    
    # Choose second index (that idx1 != idx2)
    idx2 = np.random.randint(len(X_t[0,:]))
    while idx2 == idx1:
        idx2 = np.random.randint(len(X_t[0,:]))
    
    # Get alpha
    alpha = return_alpha_jit(X_t[1,idx1],X_t[1,idx2])
    
    # Only agglomerate if alpha is larger than random number
    if alpha > np.random.rand():
        # Add volume and assign new volume to first on
        X_t[0,idx1] = X_t[0,idx1]+X_t[0,idx2] # volume
        
        # Mean zeta potential
        X_t[1,idx1] = (X_t[1,idx1]+X_t[1,idx2])/2 # Zeta
    
    else:
        idx2 = -1
        
    return X_t, idx2

@jit(nopython=True)
def return_alpha_jit(zet1,zet2):
    if zet1*zet2 <= 0:
        return 1
    elif zet1*zet2 > (2e-2)**2:
        return 0
    else:
        return 1-zet1*zet2/(2e-2)**2

if __name__ == '__main__':
    
    # General parameters
    exp=False
    
    # Plot setup
    scl=2
    pt.plot_init(scl_a4=2,scl=scl,figsze=[2.8,2.8],lnewdth=1.5,mrksze=5,use_locale=True)
    
    p = population_MC()         # Initialize class instance --> p contains all necessary funktions and information
    p.solve_MC()                # Solve p
    
    plt.close('all')

    ax3,fig3 = p.plot_dist(t=-1)    
    if exp: pt.plot_export('MC_t2.png',dpi=1000)
    
    ax,fig = p.plot_dist(t=0)
    ax.set_xlim(ax3.get_xlim())
    if exp: pt.plot_export('MC_t0.png',dpi=1000)
    
    ax2,fig2 = p.plot_dist(t=2)
    ax2.set_xlim(ax3.get_xlim())
    if exp: pt.plot_export('MC_t1.png',dpi=1000)
    
    
    
    
        