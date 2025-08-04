import gymnasium
from gymnasium import Env, spaces
from gymnasium.core import ObsType, ActType

from environments.constants import AGENT_POSITION_OBS_COMPONENT, HOLDS_KEY_OBS_COMPONENT, IMAGE_OBS_COMPONENT, \
    JUST_PICKED_UP_KEY_OBS_COMPONENT


class FullyObservableWrapper(gymnasium.ObservationWrapper):

    def __init__(self, env: Env[ObsType, ActType]):
        super().__init__(env)
        self.observation_space = spaces.Dict({
            AGENT_POSITION_OBS_COMPONENT: self.observation_space.get(AGENT_POSITION_OBS_COMPONENT),
            HOLDS_KEY_OBS_COMPONENT: self.observation_space.get(HOLDS_KEY_OBS_COMPONENT)
        })

    def observation(self, observation):
        """Removes all unnecessary observation components.

        Returns an observation that contains all relevant environments information (i.e. "fully observable").
        """
        del observation[IMAGE_OBS_COMPONENT]
        del observation[JUST_PICKED_UP_KEY_OBS_COMPONENT]
        return observation


class PartiallyObservableWrapper(gymnasium.ObservationWrapper):
    def __init__(self, env: Env[ObsType, ActType]):
        super().__init__(env)
        self.observation_space = spaces.Dict({
            AGENT_POSITION_OBS_COMPONENT: self.observation_space.get(AGENT_POSITION_OBS_COMPONENT),
            JUST_PICKED_UP_KEY_OBS_COMPONENT: self.observation_space.get(JUST_PICKED_UP_KEY_OBS_COMPONENT)
        })

    def observation(self, observation):
        """Removes all unnecessary observation components.

        Returns an observation that does not contain all relevant environments information (i.e. "partially observable").
        """
        del observation[IMAGE_OBS_COMPONENT]
        del observation[HOLDS_KEY_OBS_COMPONENT]
        return observation
