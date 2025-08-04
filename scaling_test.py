import sys
import subprocess
import math
import os

# Prevent oversubscription (slows down the initialization phase)
os.environ["OPENBLAS_NUM_THREADS"] = "1"
os.environ["MKL_NUM_THREADS"] = "1"
from datetime import datetime

import matplotlib.pyplot as plt

import numpy as np


from pysem.solver import WaveEquationSolver
from pysem.genbox import makebox
from pysem.bcs import NeumannBoundaryCondition as nbc


class Runner:
    def __init__(self) -> None:
        self.total_time_for_solve = 0
        self.total_iterations = 0

    def run(self, elements=400):
        x = np.linspace(0, 10, int(math.sqrt(elements) + 1))
        y = np.linspace(-3, 7, int(math.sqrt(elements) + 1))
        mesh = makebox([nbc(), nbc(), nbc(), nbc()], x, y)

        ic = lambda x, y, z: np.exp(-((x - 2) ** 2 + (y - 4) ** 2) * 10) * 10
        solver = WaveEquationSolver(mesh, 8, lambda x, y, z, t: 0, ic)

        def callback(u, time, timestep):
            curtime = datetime.now()
            try:
                curtime = datetime.now()
                self.total_time_for_solve += (curtime - self.lasttime).total_seconds()
            except:
                pass
            finally:
                self.lasttime = curtime

            self.total_iterations += 1

        solver.run(0.1, callback)
        print(self.total_time_for_solve / self.total_iterations)


def run_with(n, e):
    print(f"Running with {n} cores and {e} elements...", end="")
    try:
        process = subprocess.Popen(
            f"mpirun -n {n} poetry run python -m examples.scaling_test -e {e}",
            stdout=subprocess.PIPE,
            cwd=".",
            shell=True,
            env=os.environ,
        )
        output, err = process.communicate()
        output.decode("utf-8").strip()
        result = float(output.splitlines()[-1])
        print(f" done ({result})")
        return result
    except subprocess.CalledProcessError as e:
        print(f"Error: {e}")
        return None


if __name__ == "__main__":
    if len(sys.argv) > 1:
        Runner().run(int(sys.argv[2]))
        exit(0)
    else:
        sizes = [1, 2, 4, 8, 16, 32, 64]

        plt.subplot(2, 1, 1)

        # Strong scaling
        for elcount in [100, 1000, 10000]:
            results = []
            for i in sizes:
                results += [run_with(i, elcount)]

            plt.plot(sizes, results, label=f"Strong scaling, $n_{{el}}={elcount}$")
            plt.xscale("log")
            plt.yscale("log")

        plt.legend()
        plt.grid()
        plt.subplot(2, 1, 2)

        # Weak scaling
        for elcount in [10, 100]:
            results = []
            for i in sizes:
                results += [run_with(i, elcount * i)]

            plt.plot(
                sizes, results, label=f"Weak scaling scaling, $n_{{el}}/proc={elcount}"
            )
            plt.xscale("log")
            plt.yscale("log")
        plt.legend()
        plt.grid()
        plt.savefig("scaling.png")
        plt.show()
