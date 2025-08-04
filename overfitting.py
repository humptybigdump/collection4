# -*- coding: utf-8 -*-
"""
Created on Mon Nov 27 14:43:32 2023

@author: xy0264
"""

import numpy as np
import matplotlib.pyplot as plt
import my_plotter as mp

plt.close('all')
mp.init_plot(scl=2, scl_a4=2, page_lnewdth_cm=17, figsze=[3,2], mrksze=10)

def calc_overfit(deg, plt_test=True, plt_fit=True, ax=None):
    np.random.seed(42)
    
    x_train = np.arange(0,20,2)
    x_test = np.arange(1,21,2)
    x_c = np.linspace(0,20,1000)
    
    noise = 8
    
    y_train = x_train + (np.random.random_sample(x_train.shape)-0.5)*noise
    y_test = x_test + (np.random.random_sample(x_train.shape)-0.5)*noise
    
    #%% FIT
    mod = np.polyfit(x_train, y_train, deg=deg)
    
    y_of = np.polyval(mod, x_c)
    
    # %% RMSE
    rmse_test_of = np.sqrt(np.mean((y_test-np.polyval(mod, x_test))**2))
    rmse_train_of = np.sqrt(np.mean((y_train-np.polyval(mod, x_train))**2))
    
    # %% PLOT
    if ax is None: 
        fig, ax = plt.subplots(1,1)
     
    if plt_fit: 
        ax.plot(x_c, y_of, color='k', linestyle='-', linewidth=3, label='Fit', zorder=2)
        ax.text(0.5,0.02,'$\mathrm{RMSE}_{\mathrm{train}}='+f'{rmse_train_of:.2f}$',
                transform=ax.transAxes,horizontalalignment='center',verticalalignment='bottom',
                bbox=dict(alpha=0.8,facecolor='w', edgecolor='none',pad=1.2), fontsize=20)
        ax.set_title(f'Polynomial Fit of Degree {deg}')
    
    ax.scatter(x_train, y_train, edgecolors='black', marker='s', color=mp.green, 
               linewidths=1, label='Train Data', zorder=3)    
    
    if plt_test:
        ax.scatter(x_test, y_test, edgecolors='black', marker='o', color=mp.red, 
                   linewidths=1, label='Test Data', zorder=3)
        ax.text(0.5,0.12,'$\mathrm{RMSE}_{\mathrm{test}}='+f'{rmse_test_of:.2f}$',
                transform=ax.transAxes,horizontalalignment='center',verticalalignment='bottom',
                bbox=dict(alpha=0.8,facecolor='w', edgecolor='none',pad=1.2), fontsize=20)
        
    ax.set_xlabel('$x$ / $-$')
    ax.set_ylabel('$y$ / $-$')
    ax.grid(True)
    ax.set_ylim([-10,30])
    ax.legend(loc='upper left')
    plt.tight_layout()
    
#%% MAIN
# Parameter definition
DEG = 1
PLT_FIT = False
# PLT_FIT = True
PLT_TEST = False
# PLT_TEST = True

# Do the thing
calc_overfit(DEG, plt_test=PLT_TEST, plt_fit=PLT_FIT)



























