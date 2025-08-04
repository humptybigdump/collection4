from abc import ABC, abstractmethod
import numpy as np
import matplotlib.pyplot as plt


class PhaseGenerator(ABC):

    def __init__(self):
        return

    @abstractmethod
    def phase(self, time):

        # Base class...
        pass


class LinearPhaseGenerator(PhaseGenerator):

    def __init__(self, tau=1.0):

        PhaseGenerator.__init__(self)
        self.tau = tau

    def phase(self, time):

        phase = np.array(time) / self.tau

        return phase

    def plot(self, time):
        phase = self.phase(time)
        plt.plot(time, phase)
        plt.show()
