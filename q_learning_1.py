import random

from agents.base import Agent


class QLearningAgent(Agent):

    def __init__(self, env, alpha=0.1, gamma=0.99, epsilon=0.1):
        self.action_space = env.action_space
        self.in_training_mode = False

        self.previous_state = None

        self.q_table = {}
        self.alpha = alpha
        self.gamma = gamma
        self.epsilon = epsilon

    def toggle_training_mode(self):
        self.in_training_mode = not self.in_training_mode

    def reset(self, observation):
        state = self._determine_state(observation)
        if self._is_newfound(state):
            self._initialize_q_table_entry(state, done=False)
        self.previous_state = state

    def _determine_state(self, observation):
        return self._convert_to_hashable(observation)

    @staticmethod
    def _convert_to_hashable(dictionary_object):
        return tuple(sorted(dictionary_object.items()))

    def _is_newfound(self, state):
        return state not in self.q_table

    def choose(self, observation):
        state = self._determine_state(observation)
        if self._in_exploration_mode() or self._is_newfound(state):
            return self._choose_random()
        else:
            return self._choose_greedy(state)

    def _in_exploration_mode(self):
        return self.in_training_mode and random.random() < self.epsilon

    def _choose_random(self):
        return self.action_space.sample()

    def _choose_greedy(self, observation):
        q_values_for_state = self.q_table[observation]
        # TODO: investigate if next line (always returns FIRST max in list) introduces bias
        action = q_values_for_state.index(max(q_values_for_state))
        return action
    
    def learn(self, action, observation, reward, done):
        state = self._determine_state(observation)
        self._update_q_table(action, reward, state, done)
        self.previous_state = state

    def _initialize_q_table_entry(self, state, done):
        if done:
            self._initialize_for_terminal(state)
        else:
            self._initialize_for_nonterminal(state)

    def _initialize_for_terminal(self, state):
        self.q_table[state] = [0. for _ in range(self.action_space.n)]

    def _initialize_for_nonterminal(self, state):
        self.q_table[state] = [random.random() for _ in range(self.action_space.n)]

    def _update_q_table(self, action, reward, state, done):
        if self._is_newfound(state):
            self._initialize_q_table_entry(state, done)
