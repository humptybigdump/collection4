# -*- coding: utf-8 -*-

"""
functions to calculate a rectification column
"""
import numpy as np
import tvt_lib.VLE as f_thermo


def estimate_flux_cmo(n, F, K, nue, feed_vap_frac, n_feed):
    """Estimates the flux of the rectification column assuming constant molar overflow

    :param n: number of stages
    :param F: Feed
    :param K: distillate flux
    :param nue: reflux ratio L_0/K
    :param feed_vap_frac: vapour fraction of the feed
    :param n_feed: feed stage
    :return: G_j, L_j : the gas and liquid flux in the column
    """
    # overall balance
    S = F - K

    # Feed split
    F_G = F * feed_vap_frac
    F_L = F - F_G

    # above Feed
    L_top = K * nue
    G_top = K + L_top

    # below Feed
    L_bottom = L_top + F_L
    G_bottom = G_top - F_G

    G_j = np.zeros(n)  # enthält später [K, G_1, ... G_(n-1)]
    L_j = np.zeros(n)  # enthält später [L_0, L_1, ..., L_(n-2), S]

    for j in range(n+1):
        if j == 0:
            G_j[j] = K
        elif j > 0 and j <= n_feed:
            G_j[j] = G_top
            L_j[j-1] = L_top
        elif j > n_feed and j < n:
            G_j[j] = G_bottom
            L_j[j-1] = L_bottom
        elif j == n:
            L_j[j-1] = S

    return G_j[:, np.newaxis], L_j[:, np.newaxis]


def calc_p_vap_trays(T_trays, comp_name, properties):
    """Calculates the vapour pressure for m components and n trays

    :param T_trays: list of tray temperatures
    :param comp_name: list containing name of components
    :param properties: The properties of the substance as a pd.DataFrame. The name of the substances must be the index
    and it has to contain the columns Pc, Tc, A, B, C, D
    :return: a 2D numpy array (n x m) with the vapour pressure of all components on all trays
    """
    p_vap_trays = np.array([[f_thermo.p_vap_wagner(T_j, comp, properties) for comp in comp_name] for T_j in T_trays])
    return p_vap_trays


def calc_L_i(F, z_F, n_feed, feed_vap_frac, T_F, p_ges, comp_name, df_properties, n, m):
    """ Calculates the solution vector of the M-equation for the MESH Equation

    :param F: Feed Flux
    :param z_F: Feed composition
    :param n_feed: feed stage
    :param feed_vap_frac: feed vapour fraction
    :param T_F: Feed Temperature
    :param p_ges: pressure of rectification column
    :param comp_name: list with names of the components
    :param df_properties: The properties of the substance as a pd.DataFrame. The name of the substances must be the index
    and it has to contain the columns Pc, Tc, A, B, C, D; will be used in *f_thermo.p_vap_wagner*
    :param n: number of trays
    :param m: number of components
    :return:
    """
    L_i = np.zeros((n, m))
    F_L = F * (1 - feed_vap_frac)
    F_G = F * feed_vap_frac
    p_vap_f = np.array([f_thermo.p_vap_wagner(T_F, comp, df_properties) for comp in comp_name])
    x_F = F * z_F / (F_L + F_G * p_vap_f / p_ges)
    y_F = x_F * p_vap_f / np.sum(p_vap_f * x_F)
    L_i[n_feed - 1] = -F_G * y_F
    L_i[n_feed] = -F_L * x_F
    return L_i


def calc_v_ji(A_ji, L_i, n, m):
    """Berechnet für jede Komponente die Gleichungsmatrix A_i und deren
    Inverse, anschließend wird die Inverse mit dem Loesungsvektor L_i
    multipliziert und das Ergebnis im Vektor v_ji gespeichert.
    Gleichung 55 im TTV 2 Skript
    """

    rho_i = -(A_ji + 1)
    A_i = []
    v_ji = np.zeros((n, m))
    for i in range(m):
        A_i.append(np.diag(rho_i[:, i])
                   + np.diag(np.ones(n-1), k=1)
                   + np.diag(A_ji[:-1, i], k=-1))
        v_ji[:, i] = (np.linalg.inv(A_i)[i].dot(L_i[:, i]))

    return v_ji
