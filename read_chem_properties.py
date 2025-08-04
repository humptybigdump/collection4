"""This file contains functions to read chemical and physical properties data"""

import pandas as pd
import os


def get_component_data(comp_name, sheet, columns):
    """ extracts specified data for the chosen components from the excel file "chem_properties.xlsx"

    :param comp_name: list with the names of the component names
    :param sheet: the sheet name is either 'allgemein', 'Dampfdruck', 'dhv' or 'cp ideal'
    :param columns: list which columns should be extracted. Is has to start with the column name where the components
    are contained
    :return: pd.DataFrame containing the properties data for the given components. The name of the components is the index
    """

    file_name = os.path.join(os.path.dirname(__file__), 'chem_properties.xlsx')

    if sheet =="allgemein":
        skip_rows = 3
    elif sheet == "Dampfdruck":
        skip_rows = 8
    elif sheet == "dhv":
        skip_rows = 8
    elif sheet == "cp ideal":
        skip_rows = 13
    else:
        raise ValueError(f'The sheet "{sheet}" does not exist!')

    return pd.read_excel(file_name, sheet_name=sheet, usecols=columns, skiprows=skip_rows, index_col=0).loc[comp_name, :]
