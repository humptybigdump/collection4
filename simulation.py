
import numpy as np
import sys, os
from typing import Tuple
from systems import PhysicalSystem, StorageRing


class ProgressReport(object):
    def __init__(self, N: int, comment=''):
        self.N = N
        self.comment = comment

    def report(self, i):
        sys.stdout.write('\r')
        sys.stdout.flush()
        sys.stdout.write(f'{i: 7d} / {self.N :6d}: {100*i/self.N: 3.2f} %  {self.comment}')

    def end_report(self):
        sys.stdout.write('\n')


def save_particles(x: np.ndarray, p: np.ndarray, t: np.ndarray, folder: str) -> None:
    if not os.path.isdir(folder):
        os.mkdir(folder)
    np.savetxt(f'{folder}/x.txt', x)
    np.savetxt(f'{folder}/p.txt', p)
    np.savetxt(f'{folder}/t.txt', t)


def save_beam(x_av: np.ndarray, x_std: np.ndarray, p_av: np.ndarray, p_std: np.ndarray, folder: str) -> None:
    if not os.path.isdir(folder):
        os.mkdir(folder)
    np.savetxt(f'{folder}/x_av.txt', x_av)
    np.savetxt(f'{folder}/x_std.txt', x_std)
    np.savetxt(f'{folder}/p_av.txt', p_av)
    np.savetxt(f'{folder}/p_std.txt', p_std)


def save_sim_parameters(dt: float, N: int, subsample: int, folder: str) -> None:
    params = np.array([dt, N, subsample])
    if not os.path.isdir(folder):
        os.mkdir(folder)
    np.savetxt(f'{folder}/sim_params.txt', params, comments='dt, N, subsample')


def load_particles(folder: str) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    x = np.loadtxt(f'{folder}/x.txt')
    p = np.loadtxt(f'{folder}/p.txt')
    t = np.loadtxt(f'{folder}/t.txt')
    return x, p, t


def load_beam(folder: str) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    x_av = np.loadtxt(f'{folder}/x_av.txt')
    x_std = np.loadtxt(f'{folder}/x_std.txt')
    p_av = np.loadtxt(f'{folder}/p_av.txt')
    p_std = np.loadtxt(f'{folder}/p_std.txt')
    return x_av, x_std, p_av, p_std


def generate_bunch(x_av: float, p_av: float, x_std: float, p_std: float, correlation: float, N: int):
    mean = np.array([x_av, p_av])
    cov = np.array([[x_std**2, x_std*p_std*correlation], [x_std*p_std*correlation, p_std**2]])
    x, p = np.random.multivariate_normal(mean, cov, N).transpose()
    return x, p


def simulate(system: PhysicalSystem, x0: np.ndarray, p0: np.ndarray, dt: float, N: int, subsample: int = 1, folder: str = 'simulation'):
    """
    runs the simulation using the symplectic euler method and the equations of motion given by the physical system
    :param system:
    :param x0: initial coordinates of the particles
    :param p0: initial coordinates of the particles
    :param dt: simulation step size
    :param N: number of simulation steps
    :param subsample: only save every n-th step
    :param folder: where to store the simulation data
    :return:
    """
    # initialize arrays
    nparticles = len(x0)
    frames = 1 + int(N/subsample)
    x = np.zeros(shape=(frames, nparticles))
    p = np.zeros(shape=(frames, nparticles))
    t = np.zeros(frames)

    # save first frame
    x[0] = x0
    p[0] = p0
    t[0] = 0

    # temporary arrays
    x_ = x0
    p_ = p0
    t_ = 0

    # print progress
    progress = ProgressReport(frames-1, f'({subsample} steps per frame)')
    progress.report(0)

    # run simulation
    for i in range(1, N+1):
        x_, p_ = system.symplectic_euler(x_, p_, dt)
        t_ += dt
        if i % subsample == 0:
            frame = int(i/subsample)
            x[frame] = x_
            p[frame] = p_
            t[frame] = t_
            progress.report(frame)  # print progress
    progress.end_report()

    # compute mean and std of particles
    x_av = x.mean(axis=1)
    x_std = x.std(axis=1)
    p_av = p.mean(axis=1)
    p_std = p.std(axis=1)

    # save information
    print(f'saving to {folder} ... ', end='')
    save_particles(x, p, t, folder)
    save_beam(x_av, x_std, p_av, p_std, folder)
    save_sim_parameters(dt, N, subsample, folder)
    print('done')


def run_filamentation(storage_ring: StorageRing, dN: float, steps: int, subsample: int, nparticles: int, folder: str) -> None:
    print('simulating filamentation')
    x0, p0 = generate_bunch(0.0, 0.0, 0.015, 0.01, 0, nparticles)
    simulate(storage_ring, x0, p0, dN, steps, subsample, folder)


def run_alpha_buckets(storage_ring: StorageRing, dN: float, steps: int, subsample: int, nparticles: int, folder: str) -> None:
    print('simulating alpha buckets')
    x0ap, p0ap = generate_bunch(0.299, 0.0434, 0.025, 0.004, 0, int(nparticles/3))
    x0am, p0am = generate_bunch(0.299, -0.024, 0.020, 0.0035, 0, int(nparticles/3))
    x0rf, p0rf = generate_bunch(0.0, 0.0, 0.02, 0.004, 0, int(nparticles/3))
    simulate(storage_ring, np.array([*x0ap, *x0am, *x0rf]), np.array([*p0ap, *p0am, *p0rf]), dN, steps, subsample, folder)
