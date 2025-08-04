import gymnasium

# noinspection PyUnresolvedReferences
import environments
from agents.reinforcement_learning.watkins import WatkinsAgent


def main():
    env = gymnasium.make("DoorKey-v1", render_mode="human")
    agent = WatkinsAgent(env)

    observation, info = env.reset(seed=42)
    agent.reset(observation)

    total_reward = 0.0
    step_count = 0

    for i in range(400):
        step_count += 1

        action = agent.choose(observation)
        observation, reward, terminated, truncated, info = env.step(action)
        agent.learn(action, observation, reward, terminated or truncated)

        total_reward += reward

        if terminated or truncated:
            observation, info = env.reset()
            agent.reset(observation)

            if terminated:
                print(f"Success (after {step_count} steps)")
            else:
                print(f"Timeout (after {step_count} steps)")

            step_count = 0
            print(f"step {i}")

    print(f"Total reward: {total_reward}")
    print(agent.q_table)

    env.close()


if __name__ == '__main__':
    main()
