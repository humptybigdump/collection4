import numpy as np


class PlanarForwardKinematics:

    def __init__(self, q_init, q_dot_init):
        dimensions = len(q_init)
        self.lengths = np.ones(shape=(dimensions, 1))
        self.num_joints = dimensions
        self.offset = np.asarray([0, 0])
        self.q = q_init
        self.q_dot = q_dot_init
        self.x = self.get_forward_kinematics()

    def get_forward_kinematics(self):
        accumulated_theta = np.cumsum(self.q, axis=0)

        endeffector = np.zeros(shape=(self.num_joints + 1, 2))

        x = np.cos(accumulated_theta) * self.lengths
        y = np.sin(accumulated_theta) * self.lengths
        endeffector[1, 0] = x[0, :]
        endeffector[1, 1] = y[0, :]
        for i in range(1, self.num_joints):
            endeffector[i + 1, 0] = x[i, :] + endeffector[i, 0]
            endeffector[i + 1, 1] = y[i, :] + endeffector[i, 1]

        return endeffector

    def get_jacobian(self):
        end_effector = self.x[-1, :]
        p = (end_effector - self.x[:-1, :])
        jac = np.vstack([-p[:, 1], p[:, 0]])

        return jac


