""" Program to calculate the Rueckstandslinien for given starting mole fractions and Separation factors of a mixture
containing three substances. The result is plotted in a cartesian coordinate system where x_i = f(N_L/N_L_0) and a
ternary diagram.

Using Python 3.7

15.11.2020 Anh Thi Pham
"""

from scipy import optimize  # Version 1.5.4
import plotly.graph_objects as go  # Version 4.12.0
import pandas as pd  # Version 1.1.4

# ==========================Input Parameters=========================

# Start composition at N_L/N_L_0 = 1
x_0 = [0.2, 0.55, 0.25]

# Separation Factors
SF_21 = 0.4
SF_31 = 0.2
# ====================================================================


def calc_x1(x, x_0, SF_21, SF_31, N_L, N_L_0):
    """ This function is used in *calc_x_numeric* to calculate the value for x numerically.

    :param x: The mole fraction of component 1 for a given N_L/N_L_0; the value is unknown
    :param x_0: The starting mole fractions at N_L/N_L_0 = 1 as list: [x_component1, x_component2, x_component3]
    :param SF_21: Separation factor between component 2 and 1
    :param SF_31: Separation factor between component 3 and 1
    :param N_L: Amount of substance in the liquid phase
    :param N_L_0: Amount of substance in the liquid phase at N_L/N_L_0 = 1
    :return: scalar function that equals 0
    """
    return x + \
           x_0[1] * pow((x / x_0[0]), SF_21) * pow((N_L / N_L_0), SF_21 - 1) + \
           x_0[2] * pow((x / x_0[0]), SF_31) * pow((N_L / N_L_0), SF_31 - 1) - 1


def calc_x_numeric(x_0, SF_21, SF_31, N_L, N_L_0):
    """Calculates the mole fraction of all component for N_L/N_L_0 and given start parameters numerically using
    scipy.optimize.root_scalar

    :param x_0: The starting mole fractions at N_L/N_L_0 = 1 as list: [x_component1, x_component2, x_component3]
    :param SF_21: Separation factor between component 2 and 1
    :param SF_31: Separation factor between component 3 and 1
    :param N_L: Amount of substance in the liquid phase
    :param N_L_0: Amount of substance in the liquid phase at N_L/N_L_0 = 1
    :return: mole fractions of all component for N_L/N_L_0
    """
    x_1_1 = optimize.root_scalar(calc_x1, args=(x_0, SF_21, SF_31, N_L, N_L_0), bracket=[0, 1]).root
    x_2_1 = x_0[1] * pow((x_1_1 / x_0[0]), SF_21) * pow((N_L / N_L_0), SF_21 - 1)
    x_3_1 = x_0[2] * pow((x_1_1 / x_0[0]), SF_31) * pow((N_L / N_L_0), SF_31 - 1)
    return [x_1_1, x_2_1, x_3_1]


def calc_rueckstandlinie(x_0, SF_21, SF_31):
    """Calculates the Rueckstandslinie for N_L/N_L_0 in the range(0,1,0.1)

    :param x_0: The starting mole fractions at N_L/N_L_0 = 1 as list: [x_component1, x_component2, x_component3]
    :param SF_21: Separation factor between component 2 and 1
    :param SF_31: Separation factor between component 3 and 1
    :return: pd.dataframe with the columns ['N_L/N_L_0', 'x_component_1', 'x_component_2', 'x_component_3']
    """
    N_L_0 = 1000
    df_x = pd.DataFrame([[N_L / N_L_0] + calc_x_numeric(x_0, SF_21, SF_31, N_L, N_L_0) for N_L in range(1, 1001, 1)],
                        columns=['N_L/N_L_0', 'x_component_1', 'x_component_2', 'x_component_3'])
    return df_x


def plot_rueckstandlinie_cartesian(df_x):
    """ Plots the rueckstandslinie in a cartesian coordinate system as x_i = f(N_L/N_L_0) where the x-Axis is N_L/N_L_0
    and the y-Axis is the mole fraction of the components

    :param df_x: pd.dataframe with the columns ['N_L/N_L_0', 'x_component_1', 'x_component_2', 'x_component_3']
    """
    fig = go.Figure()
    fig.add_trace(go.Scatter(x=df_x['N_L/N_L_0'], y=df_x['x_component_1'],
                             name='Component 1',
                             mode='lines+markers',
                             marker={'size': 2},
                             line=dict(dash='dash')))
    fig.add_trace(go.Scatter(x=df_x['N_L/N_L_0'], y=df_x['x_component_2'],
                             name='Component 2',
                             mode='lines+markers',
                             marker={'size': 2},
                             line=dict(dash='dash')))
    fig.add_trace(go.Scatter(x=df_x['N_L/N_L_0'], y=df_x['x_component_3'],
                             name='Component 3',
                             mode='lines+markers',
                             marker={'size': 2},
                             line=dict(dash='dash')))
    fig.update_layout(xaxis_title='N_L/N_L_0',
                      yaxis_title='x')
    fig.update_xaxes(autorange="reversed")
    fig.show()


def plot_rueckstandslinie_ternary(df_x):
    """Plots the rueckstandslinie in a ternary diagram

    :param df_x: pd.dataframe with the columns ['N_L/N_L_0', 'x_component_1', 'x_component_2', 'x_component_3']

    """
    fig = go.Figure(go.Scatterternary(a=df_x['x_component_1'],
                                      b=df_x['x_component_2'],
                                      c=df_x['x_component_3'],
                                      mode='lines+markers',
                                      marker={'size': 4})
                    )
    fig.update_layout(ternary={'aaxis': {'title': 'Component 1'},
                               'baxis': {'title': 'Component 2'},
                               'caxis': {'title': 'Component 3'}})
    fig.show()
    pass


if __name__ == '__main__':
    df_x = calc_rueckstandlinie(x_0, SF_21, SF_31)
    plot_rueckstandlinie_cartesian(df_x)
    plot_rueckstandslinie_ternary(df_x)
