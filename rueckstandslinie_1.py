# rueckstandslinie.py
# Python 3.8.13

# Autor: Christian Michel
# Datum 27.10.2022

"""berchnet Rückstandslinie, momentanes und kumuliertes Produkt der Destillation einer ternären Mischung
und stellt sie grafisch dar als reguläre Plots und gemeinsamen ternären Plot;
die Plots können angezeigt und/oder gespeichert werden"""

# für type hints, würde auch ohne funktionieren aber verbessert Lesbarkeit und Dokumentation
from matplotlib.figure import Figure
from typing import List, Tuple  # ab Python 3.10 nicht nötig, stattdessen 'list' und 'tuple' ohne import verwenden
# zur Berechnung nötig
import numpy as np
from scipy import optimize
import pandas as pd
# zur grafischen Darstellung
import matplotlib.pyplot as plt
import ternary


def gleichung10(z1: float, zi0: List[float], w21: float, w31: float, Ni: float) -> float:
    """gibt Gleichung 10 aus 'Trennstufenkonzept.pdf' zurück, wird in der Berechning von z1 verwendet
    
    :param z1:  Molanteil Komponente 1, soll mit dieser Gleichung iterativ bestimmt werden
    :param zi0: Molanteile der Vorlage
    :param w21: Trennfaktor von Komponenten 2 und 1
    :param w31: Trennfaktor von Komponenten 3 und 1
    :param Ni:  Anteil der noch nicht verdampften Stoffmenge

    :return:    Residuum von Gleichung 10, soll 0 werden
    """
    return z1 - 1 +\
        zi0[1] * pow(z1/zi0[0], w21) * pow(Ni, w21 - 1) +\
        zi0[2] * pow(z1/zi0[0], w31) * pow(Ni, w31 - 1)


def calc_z1_rueckstand(zi0: List[float], w21: float, w31: float, Ni: float) -> List[float]:
    """berechnet Zusammensetzung des Rückstands
    
    :param zi0: Molanteile der Vorlage
    :param w21: Trennfaktor von Komponenten 2 und 1
    :param w31: Trennfaktor von Komponenten 3 und 1
    :param Ni:  Anteil der noch nicht verdampften Stoffmenge

    :return:    Molanteile von Komponenten 1, 2 und 3 im Rückstand
    """
    # z1 wird iterativ mit Gl. 19 bestimmt
    z1 = optimize.root_scalar(gleichung10, args=(zi0, w21, w31, Ni), bracket=[0, 1]).root
    # z2 und z3 werden mit Gl. 9 aus z1 berechnet
    z2 = zi0[1] * pow(z1/zi0[0], w21) * pow(Ni, w21 - 1)
    z3 = zi0[2] * pow(z1/zi0[0], w31) * pow(Ni, w31 - 1)
    return [z1, z2, z3]


def calc_rueckstandslinie(zi0: List[float], w21: float, w31: float, stepnum: int = 100) -> pd.DataFrame:
    """berechnet die vollständige Rückstandslinie
    
    :param zi0:     Molanteile der Vorlage
    :param w21:     Trennfaktor von Komponenten 2 und 1
    :param w31:     Trennfaktor von Komponenten 3 und 1
    :param stepnum: Anzahl der Intervalle zwischen 0 und 1, höherer Wert liefert mehr Datenpunkte, default=100

    :return:    DataFrame zur Rückstandslinie
    """
    df = pd.DataFrame(
        [[Ni] + calc_z1_rueckstand(zi0, w21, w31, Ni) for Ni in np.linspace(0, 1, stepnum+1)],
        columns = ["N_L/N_L_0", "z_1", "z_2", "z_3"]
    )
    return df


def calc_mom_prod(df_rueckstand: pd.DataFrame, w21:float, w31: float) -> pd.DataFrame:
    """berechnet das momentane Destillat
    
    :param df_rueckstand:   Daten der Rückstandslinie
    :param w21:             Trennfaktor von Komponenten 2 und 1
    :param w31:             Trennfaktor von Komponenten 3 und 1

    :return:    DataFrame zum momentanen Produkt
    """
    # Gleichung 17
    z1 = 1 / (1 + w21 * df_rueckstand['z_2']/df_rueckstand['z_1'] + w31 * df_rueckstand['z_3']/df_rueckstand['z_1'])
    z1.name = "z_1"
    # Gleichung 16
    z2 = z1 * w21 * df_rueckstand['z_2']/df_rueckstand['z_1']
    z2.name = "z_2"
    z3 = z1 * w31 * df_rueckstand['z_3']/df_rueckstand['z_1']
    z3.name = "z_3"

    df = pd.concat([df_rueckstand["N_L/N_L_0"], z1, z2, z3], axis=1)
    
    return df


def calc_kum_prod(df_rueckstand: pd.DataFrame, zi0: List[float]) -> pd.DataFrame:
    """berechnet das kumulierte Destillat
    
    :param df_rueckstand:   Daten der Rückstandslinie
    :param w21:             Trennfaktor von Komponenten 2 und 1
    :param w31:             Trennfaktor von Komponenten 3 und 1

    :return:    DataFrame zum kumulierten Produkt
    """
    # Gleichung 15
    z1 = 1 / (1 - df_rueckstand["N_L/N_L_0"]) * zi0[0] - df_rueckstand["N_L/N_L_0"] / (1 - df_rueckstand["N_L/N_L_0"]) * df_rueckstand["z_1"]
    z1.name = "z_1"
    z2 = 1 / (1 - df_rueckstand["N_L/N_L_0"]) * zi0[1] - df_rueckstand["N_L/N_L_0"] / (1 - df_rueckstand["N_L/N_L_0"]) * df_rueckstand["z_2"]
    z2.name = "z_2"
    z3 = 1 / (1 - df_rueckstand["N_L/N_L_0"]) * zi0[2] - df_rueckstand["N_L/N_L_0"] / (1 - df_rueckstand["N_L/N_L_0"]) * df_rueckstand["z_3"]
    z3.name = "z_3"
    
    df = pd.concat([df_rueckstand["N_L/N_L_0"], z1, z2, z3], axis=1)

    return df


def plot_rect(df_list: List[pd.DataFrame], labels: List[str], title: str) -> Figure:
    """ plottet alle DataFrames nebeneinander

    :param df_list: Liste der zu plottenden Daten
    :param labels:  Liste der Titel der Subplots
    :param title:   Titel der Abbildung

    :return:        Abbildung
    """
    fig, axs = plt.subplots(ncols=3, figsize=(11, 4), constrained_layout=True)
    fig.suptitle(title)

    for ax, df, label in zip(axs, df_list, labels):

        ax.plot(df["N_L/N_L_0"], df["z_1"], 'r', label=r'$\tilde{z}_{1}$')
        ax.plot(df["N_L/N_L_0"], df["z_2"], 'g', label=r'$\tilde{z}_{2}$')
        ax.plot(df["N_L/N_L_0"], df["z_3"], 'b', label=r'$\tilde{z}_{3}$')
        ax.grid()
        ax.set_title(label)
        ax.set_xlabel(r"$N_L / N_{L0}$")
        ax.set_ylabel(r"$z_i$")
        ax.set_xlim((1, 0))
        ax.set_ylim((0, 1))
        ax.legend()
        ax.set_aspect('equal', adjustable='box')
    
    return fig


def plot_tern(df_list: List[pd.DataFrame], labels: List[str], title: str, zi0: Tuple[float, float, float]) -> Figure:
    """ plottet alle DataFrames in einem ternären Diagramm

    :param df_list: Liste der zu plottenden Daten
    :param labels:  Liste der Titel der Linien
    :param title:   Titel der Abbildung
    :param zi0:     Anfangszusammensetzung

    :return:        ternäres Diagramm
    """
    # Achsen und Beschriftungen
    fig, tax = ternary.figure()
    tax.boundary(linewidth=2.0)
    tax.gridlines(color="black", multiple=0.1)
    fontsize = 12
    offset = 0.18
    tax.boundary()
    tax.left_axis_label("<--"+r'$\tilde{z}_{2}$', fontsize=fontsize, offset=offset)
    tax.right_axis_label("<--"+r'$\tilde{z}_{1}$', fontsize=fontsize, offset=offset)
    tax.bottom_axis_label(r'$\tilde{z}_{3}$'+"-->", fontsize=fontsize, offset=offset)

    # Ausgangszusammensetzung
    tax.plot([zi0], marker='o', color='black', markersize=4)

    # Darstellen der Daten
    for df, label in zip(df_list, labels):
        # Umformatieren der Daten für ternary, eine Liste von Tupeln wird erwartet
        points = list(zip(df['z_1'], df['z_2'], df['z_3']))
        tax.plot(points, marker='o', markersize=1, label=label)

    # Formatieren der Achsen
    tax.ticks(multiple=0.1, linewidth=1, offset=0.025, tick_formats="%.1f")
    tax.get_axes().axis('off')
    tax.clear_matplotlib_ticks()
    tax.legend(loc='upper left')
    fig.suptitle(title, y=0.98)

    return fig
    

def main(show: bool = True, save: bool = False) -> None:
    """Hauptprogramm

    :param show: gibt an ob die Plots gezeigt werden sollen
    :param save: gibt an ob die Plots gespeichert werden sollen
    """
    #Vorgabe von Daten
    zi0 = [0.2, 0.55, 0.25] # Molanteile der Vorlage
    w21 = 0.4               # Trennfaktor Komponenten 2 und 1
    w31 = 0.2               # Trennfaktor Komponenten 3 und 1
    title = "Destillation eines ternären Gemisches"
    labels = ["Rückstand", "mom. Produkt", "kum. Produkt"]
    # Berechnungen
    df_rueckstand = calc_rueckstandslinie(zi0, w21, w31)    # DataFrame der Rückstandslinie
    df_momentan = calc_mom_prod(df_rueckstand, w21, w31)    # DataFrame des momentanen Produkts
    df_kumuliert = calc_kum_prod(df_rueckstand, zi0)        # DataFrame des kumulierten Produkts
    # Plots
    fig_rect = plot_rect([df_rueckstand, df_momentan, df_kumuliert], labels, title)
    fig_tern = plot_tern([df_rueckstand, df_momentan, df_kumuliert], labels, title, tuple(zi0))
    if show:
        plt.show()
    if save:
        fig_rect.savefig("Destillation.png")
        fig_tern.savefig("Destillation_ternär.png")


if __name__ == "__main__":
    main()