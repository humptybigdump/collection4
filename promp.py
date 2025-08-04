from itertools import cycle
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.pyplot import cm


def plot_mean_and_std(time, mean_traj, std_traj, indices=None):
    color_cycle = cycle(np.linspace(0, 1, 10))
    color_map = cm.get_cmap('rainbow')

    plt.figure()

    lower_bound = mean_traj - 2 * std_traj
    upper_bound = mean_traj + 2 * std_traj

    x = time
    color = color_map(next(color_cycle))

    plt.fill_between(x, lower_bound, upper_bound, color=color, alpha=0.5)

    plt.plot(x, mean_traj, color=color)

    plt.xlabel('time')
    plt.ylabel('q')

    plt.autoscale(enable=True, axis='x', tight=True)
    plt.show()


class ProMP:
    def __init__(self,
                 basis_generator,
                 ):

        self.basis_generator = basis_generator

        self.n_weights = basis_generator.num_basis
        self._mu = np.zeros(self.n_weights)
        self._cov_mat = np.eye(self.n_weights)

    def set_mean(self, mu):
        self._mu = mu

    def set_cov_mat(self, cov_mat):
        self._cov_mat = cov_mat

    @property
    def mu(self):
        return self._mu

    @property
    def cov_mat(self):
        return self._cov_mat

    def mean_trajectory(self, time):
        basis, basis_der = self.basis_generator.basis_and_der(time=time)

        duration = time[-1] - time[0]

        des_pos = basis @ self.mu
        des_vel = basis_der @ self.mu / duration

        return des_pos, des_vel

    def get_trajectory_samples(self, time, n_samples=1):
        basis = self.basis_generator.basis(time=time)
        weights = np.random.multivariate_normal(self.mu, self.cov_mat, n_samples)
        weights = weights.transpose()

        trajectories = basis @ weights
        return trajectories

    def get_mean_and_std_trajectory(self, time):
        basis = self.basis_generator.basis(time=time)
        trajectory_mean = basis.dot(self.mu.transpose())
        std_trajectory = np.zeros(len(time))

        for i in range(len(time)):

            basis_single_t = basis[[i], :]
            variance_time_step = basis_single_t.dot(self.cov_mat).dot(basis_single_t.transpose())
            std_trajectory[i] = np.sqrt(variance_time_step)

        return trajectory_mean, std_trajectory

    def plot_promp(self, time, indices=None):
        trajectory_mean, std_trajectory = self.get_mean_and_std_trajectory(time)

        plot_mean_and_std(time, trajectory_mean, std_trajectory, indices)

    def plot_trajectory_samples(self, time, n_samples):
        trajectory_samples = self.get_trajectory_samples(time, n_samples)
        plt.plot(time, trajectory_samples[:, :])
        plt.xlabel('time')
        plt.ylabel('q')

        plt.autoscale(enable=True, axis='x', tight=True)
        plt.show()
