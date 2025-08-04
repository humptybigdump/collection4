import os

###############################################################################
###                                                                         ###
###                        WRITE FIELD OUTPUT                               ###
###                                                                         ###
###############################################################################

# Please import this class in your code via
# from src.output import FieldOutput



class FieldOutput:

    def __init__(self, folder):
        self.folder = folder
        os.makedirs(self.folder, exist_ok=True)
        self.myCellData = {}

    def add_scalar_field(self, array, tag):
        my_array = array.copy()
        self.myCellData.update({tag: my_array})

    def add_materials(self, array):
        self.add_scalar_field(array, 'Materials')

    def add_stress(self, field):
        self.add_scalar_field(field[0, :, :, :], 'stress_11')
        self.add_scalar_field(field[1, :, :, :], 'stress_22')
        self.add_scalar_field(field[2, :, :, :], 'stress_33')
        self.add_scalar_field(field[3, :, :, :], 'stress_23')
        self.add_scalar_field(field[4, :, :, :], 'stress_13')
        self.add_scalar_field(field[5, :, :, :], 'stress_12')

    def add_strain(self, field):
        self.add_scalar_field(field[0, :, :, :], 'strain_11')
        self.add_scalar_field(field[1, :, :, :], 'strain_22')
        self.add_scalar_field(field[2, :, :, :], 'strain_33')
        self.add_scalar_field(field[3, :, :, :], 'strain_23')
        self.add_scalar_field(field[4, :, :, :], 'strain_13')
        self.add_scalar_field(field[5, :, :, :], 'strain_12')

    def add_flux(self, field):
        self.add_scalar_field(field[0, :, :, :], 'flux_x')
        self.add_scalar_field(field[1, :, :, :], 'flux_y')
        self.add_scalar_field(field[2, :, :, :], 'flux_z')

    def add_gradient(self, field):
        self.add_scalar_field(field[0, :, :, :], 'grad_x')
        self.add_scalar_field(field[1, :, :, :], 'grad_y')
        self.add_scalar_field(field[2, :, :, :], 'grad_z')

    def write(self, filename='output'):

        outputfilename = os.path.join(self.folder, filename)

        if len(self.myCellData) > 0:
            from pyevtk.hl import imageToVTK
            imageToVTK(outputfilename, cellData=self.myCellData)
            print(f'Output file written to {outputfilename}')
