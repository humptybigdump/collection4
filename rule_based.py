from agents.base import Agent
from environments.constants import HOLDS_KEY_OBS_COMPONENT, AGENT_POSITION_OBS_COMPONENT, \
    JUST_PICKED_UP_KEY_OBS_COMPONENT
from environments.custom_minigrid import OneDimensionalMiniGridEnv


class FullObservabilityAgent(Agent):

    def __init__(self, env: OneDimensionalMiniGridEnv):
        self.actions = env.unwrapped.actions

    def choose(self, observation):
        if not observation[HOLDS_KEY_OBS_COMPONENT]:
            if observation[AGENT_POSITION_OBS_COMPONENT] > 0:
                return self.actions.left
            else:
                return self.actions.pickup
        else:
            return self.actions.right


class PartialObservabilityAgent(Agent):

    def __init__(self, env: OneDimensionalMiniGridEnv):
        self.actions = env.unwrapped.actions
        self.carries_unused_key = False

    def choose(self, observation):
        self.carries_unused_key = self.carries_unused_key or observation[JUST_PICKED_UP_KEY_OBS_COMPONENT]
        if not self.carries_unused_key:
            if observation[AGENT_POSITION_OBS_COMPONENT] > 0:
                return self.actions.left
            else:
                return self.actions.pickup
        else:
            if observation[AGENT_POSITION_OBS_COMPONENT] == 2:
                self.carries_unused_key = False
            return self.actions.right
