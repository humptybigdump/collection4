import gymnasium

from agents.base_agent import Agent


class RandomAgent(Agent):

    def __init__(self, env: gymnasium.Env):
        self.action_space = env.action_space
        self.total_reward = 0.0

    def choose(self, observation):
        return self.action_space.sample()
