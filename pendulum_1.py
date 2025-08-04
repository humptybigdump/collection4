import math
import sys

import numpy as np
import pygame


class Ball(object):
    def __init__(self, XY, radius, cmode=0):  # Set ball coordenates and radius
        self.x = XY[0]
        self.y = XY[1]
        self.radius = radius
        if cmode == 0:
            self.color = PendulumGame.DARK_RED
        elif cmode == 1:
            self.color = PendulumGame.DARK_GREEN
        elif cmode == 2:
            self.color = PendulumGame.DARK_BLUE

    def draw(self, bg):  # Draw circle and line based on XY coordinates
        pygame.draw.lines(bg, PendulumGame.BLACK, False, [(PendulumGame.WIDTH / 2, 50), (self.x, self.y)], 2)
        pygame.draw.circle(bg, PendulumGame.BLACK, (self.x, self.y), self.radius)
        pygame.draw.circle(bg, self.color, (self.x, self.y), self.radius - 2)

    def set_pos(self, angle, length):  # with angle and length calculate x and y position
        self.x = round(PendulumGame.WIDTH / 2 + length * math.sin(angle))
        self.y = round(50 + length * math.cos(angle))

    def get_angle_length(self):  # Send back the length and angle at the first click on screen
        length = math.sqrt(math.pow(self.x - PendulumGame.WIDTH / 2, 2) + math.pow(self.y - 50, 2))
        angle = math.asin((self.x - PendulumGame.WIDTH / 2) / length)
        return angle, length


class PendulumGame:
    # COLORS
    WHITE = (255, 255, 255)
    BLACK = (0, 0, 0)
    GRAY = (150, 150, 150)
    DARK_RED = (150, 0, 0)
    DARK_GREEN = (0, 150, 0)
    DARK_BLUE = (0, 0, 150)
    # window size
    WIDTH, HEIGHT = 800, 400  # set the width and height of the window

    def __init__(self, gravity, framerate, damping=1.0, obs_noise_std=0.5):
        self.vel = 0  # velocity that angle is increased and damped
        self.Aacc = 0  # acceleration
        self.gravity = gravity  # is kinda the g-factor of the simulation
        self.damping = damping

        self.framerate = framerate
        self.dt = 1 / self.framerate
        self.obs_noise_std = obs_noise_std

        self.real_pendulum = Ball((PendulumGame.WIDTH / 4, 50), 15)
        self.kf_pendulum = Ball((PendulumGame.WIDTH / 4, 50), 15, cmode=1)
        self.obs_pendulum = Ball((PendulumGame.WIDTH / 4, 50), 15, cmode=2)
        self.angle, self.length = self.real_pendulum.get_angle_length()

    def start_gui(self):
        # BEFORE START
        pygame.init()
        self.background = pygame.display.set_mode((PendulumGame.WIDTH, PendulumGame.HEIGHT))
        self.GAME_FONT = pygame.font.Font('freesansbold.ttf', 32)
        self.clock = pygame.time.Clock()

    def grid(self):  # Draw a grid behind the pendulum
        for x in range(50, PendulumGame.WIDTH, 50):
            pygame.draw.lines(self.background, PendulumGame.GRAY, False, [(x, 0), (x, PendulumGame.HEIGHT)])
            for y in range(50, PendulumGame.HEIGHT, 50):
                pygame.draw.lines(self.background, PendulumGame.GRAY, False, [(0, y), (PendulumGame.WIDTH, y)])
        pygame.draw.circle(self.background, PendulumGame.BLACK, (int(PendulumGame.WIDTH / 2), 50), 5)

    def redraw(self):  # Clean up the screen and start a new grid and new frame of pendulum with new coordinates
        self.background.fill(PendulumGame.WHITE)
        self.grid()
        label = self.GAME_FONT.render('Red: Original, Green: KF', False, (0, 0, 0))
        self.background.blit(label, (0, 0))
        self.real_pendulum.draw(self.background)
        self.kf_pendulum.draw(self.background)
        self.obs_pendulum.draw(self.background)

        pygame.display.update()

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                pygame.quit()
                return True

        return False


    def step_physics(self):
        self.clock.tick(self.framerate)
        self.Aacc = -self.gravity * math.sin(self.angle)
        self.vel += self.Aacc * self.dt
        self.vel *= self.damping  # damping factor
        self.angle += self.vel * self.dt
        self.real_pendulum.set_pos(self.angle, self.length)

        obs = self.angle + np.random.randn() * self.obs_noise_std
        self.obs_pendulum.set_pos(obs, self.length+140)
        return obs

    def set_kf_angle(self, kf_angle):
        self.kf_pendulum.set_pos(kf_angle, self.length + 70)
