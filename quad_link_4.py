import numpy as np
import matplotlib.pyplot as plt
from ex4.planar_forward_kinematics import PlanarForwardKinematics


class QuadLink(PlanarForwardKinematics):

    def __init__(self,
                 q_init=np.zeros(shape=(4, 1)),
                 q_dot_init=np.zeros(shape=(4, 1)),
                 goal=np.ones(2)):
        assert q_init.shape == (4, 1)
        assert q_dot_init.shape == (4, 1)

        PlanarForwardKinematics.__init__(self, q_init=q_init, q_dot_init=q_dot_init)

        self.total_len = np.sum(self.lengths)

        self.minRangeAction = -100 * np.ones([4, 1])
        self.maxRangeAction = 100 * np.ones([4, 1])
        self.dt = 0.01
        self.t = 0
        self.q_init = q_init
        self.q_dot_init = q_dot_init
        self.goal = goal
        self.ax = None

    def reset(self):
        self.ax = None
        self.t = 0
        PlanarForwardKinematics.__init__(self, q_init=self.q_init, q_dot_init=self.q_dot_init)

    def step(self, u):
        u = np.maximum(self.minRangeAction, np.minimum(u, self.maxRangeAction))

        q_new, q_dot_new = self._simulate_quad_link(u)
        self.q = q_new
        self.q_dot = q_dot_new

        self.x = self.get_forward_kinematics()

        c = -np.mean((self.goal - self.x[-1, :])**2)

        self.t += 1

        return c

    def _simulate_quad_link(self, u):
        q_dot_new = self.q_dot + self.dt * u
        q_new = self.q + self.dt * self.q_dot + self.dt ** 2 / 2 * u
        return q_new, q_dot_new

    def get_error(self):
        return (self.goal - self.x[-1, :]).reshape((-1, 1))

    def render(self):
        if self.ax is None:
            fig, self.ax = plt.subplots()

        self.ax.clear()

        si = np.transpose(np.stack([self.x[:-1, :], self.x[1:, :]], axis=2), [0, 2, 1])

        plt.xlim(-4.5, 4.5), plt.ylim(-4.5, 4.5)
        self.ax.plot(si[:, 0, 0],
                     si[:, 0, 1],
                     si[:, -1, 0],
                     si[:, -1, 1], marker='o', color='k')

        self.ax.plot(self.goal[0], self.goal[1], marker='x', markersize=10)

        plt.pause(self.dt)
