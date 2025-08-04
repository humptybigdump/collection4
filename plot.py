
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation, FFMpegWriter  # , PillowWriter
from matplotlib.gridspec import GridSpec, SubplotSpec
from matplotlib.figure import Axes
from simulation import load_particles, load_beam
from systems import PhysicalSystem, StorageRing
from typing import Tuple


class AnimationPlot(object):
    def __init__(self, system: PhysicalSystem, folder: str, **kwargs):
        """
        Class for visualizing the simulated data in an animation.
        Different animated subplots can be added.
        :param system: physical system used for plotting the hamiltonian etc.
        :param folder: where the simulated data is stored at
        :param kwargs: keywords for setting up the plot, possible ones are: figsize, nrows, ncols, x_lim, p_lim, t_lim, H_lim, V_lim, meshgrid_size
        """
        self.system = system

        # figure
        self.fig = plt.figure(figsize=kwargs.get('figsize', None))
        self.nrows = kwargs.get('nrows', 1)
        self.ncols = kwargs.get('ncols', 1)

        # plotting parameters
        self.x_lim = kwargs.get('x_lim', None)
        self.p_lim = kwargs.get('p_lim', None)
        self.t_lim = kwargs.get('t_lim', None)
        self.H_lim = kwargs.get('H_lim', None)
        self.V_lim = kwargs.get('V_lim', None)
        self.meshgrid_size = kwargs.get('meshgrid_size', (400, 200))

        # possible axes
        self.ax_phase_space = None
        self.ax_potential = None
        self.ax_x_distribution = None
        self.ax_p_distribution = None
        self.ax_x_evolution = None
        self.ax_p_evolution = None

        # possible artists
        self.scatter_phase_space = None
        self.scatter_potential = None
        self.bins_x = None
        self.patches_x_distribution = None
        self.bins_p = None
        self.patches_p_distribution = None
        self.line_x_av_evolution = None
        self.collection_x_std_evolution = None
        self.line_p_av_evolution = None
        self.collection_p_std_evolution = None
        self.annotation = None

        # load data
        try:
            self.x, self.p, self.t = load_particles(folder)
            self.x_av, self.x_std, self.p_av, self.p_std = load_beam(folder)
        except OSError:
            pass

    def animation_function(self, i, saveframes=None, savepath='', subsample=1, repeatframe=1):
        """
        updates all the parameters in the animation if the corresponding subplot has been added
        :param i: frame
        :param saveframes: list of frame numbers to be saved as a png, only if the frame is available
        :param savepath: where to save the video/pictures
        :param subsample: only show every n-th frame
        :param repeatframe: can be used instead of changing the fps rate
        :return:
        """
        # get correct frame
        i = int(i/repeatframe)
        if saveframes is None:
            saveframes = []
        i *= subsample

        # animate particles in phase space
        if self.scatter_phase_space is not None:
            self.scatter_phase_space.set_offsets(np.array([self.x[i], self.p[i]]).transpose())

        # update annotation (only for systems with a tune nu_z)
        if self.annotation is not None:
            try:
                self.annotation.set_text(f'$N$ = {int(self.t[i])}, $N\\cdot \\nu_z$ = {int(self.t[i])*self.system.nu_z:.2f}')
            except AttributeError:
                pass

        # animate particles in potential
        if self.scatter_potential is not None:
            self.scatter_potential.set_offsets(np.array([self.x[i], self.system.potential(self.x[i])]).transpose())

        # update x distribution histogram
        if self.patches_x_distribution is not None:
            n, bins = np.histogram(self.x[i], self.bins_x, density=True)
            for h, rect in zip(n, self.patches_x_distribution):
                rect.set_height(h)

        # update p distribution histogram
        if self.patches_p_distribution is not None:
            n, bins = np.histogram(self.p[i], self.bins_p, density=True)
            for h, rect in zip(n, self.patches_p_distribution):
                rect.set_width(h)

        # update x, sigma_x evolution
        if self.line_x_av_evolution is not None:
            self.line_x_av_evolution.set_xdata(self.t[:i+1])
            self.line_x_av_evolution.set_ydata(self.x_av[:i+1])
        if self.collection_x_std_evolution is not None:
            self.ax_x_evolution.collections.clear()
            self.collection_x_std_evolution = self.ax_x_evolution.fill_between(self.t[:i+1], self.x_av[:i+1] + self.x_std[:i+1], self.x_av[:i+1] - self.x_std[:i+1], color='b', alpha=0.2)

        # update p, sigma_p evolution
        if self.line_p_av_evolution is not None:
            self.line_p_av_evolution.set_xdata(self.t[:i+1])
            self.line_p_av_evolution.set_ydata(self.p_av[:i+1])
        if self.collection_p_std_evolution is not None:
            self.ax_p_evolution.collections.clear()
            self.collection_p_std_evolution = self.ax_p_evolution.fill_between(self.t[:i+1], self.p_av[:i+1] + self.p_std[:i+1], self.p_av[:i+1] - self.p_std[:i+1], color='b', alpha=0.2)

        # save individual frame to png
        if i in saveframes:
            fig = plt.gcf()
            fig.savefig(f'{savepath}/frame_{i:2d}.png')

    def animate(self, savepath='', saveframes=None, save_video=False, subsample=1, interval=1, repeatframe=1, show=True):
        """
        run the animation
        :param savepath: where to save videos/pictures
        :param saveframes: save individual frames as png, if these frames are shown
        :param save_video: save the video
        :param subsample: only show every n-th frame
        :param interval: time between frames
        :param repeatframe: repeat frames (alternate way for adjusting interval between frames)
        :return:
        """
        animation = FuncAnimation(plt.gcf(), func=self.animation_function, fargs=(saveframes, savepath, subsample, repeatframe), frames=int(len(self.x) / subsample*repeatframe),
                                  interval=interval, repeat=False, repeat_delay=2000)

        if save_video:
            print('saving video ...', end='')
            # writergif = PillowWriter(fps=30)
            # animation.save(f'{savepath}/animation.gif', writer=writergif)
            writervideo = FFMpegWriter(fps=30)
            try:
                animation.save(f'{savepath}/animation.avi', writer=writervideo, savefig_kwargs={'transparent': False, 'facecolor': 'white'})
            except FileNotFoundError:
                print('Could not save file, please ensure that ffmpeg is installed')
            else:
                print('done')
        if show:
            plt.show()
        plt.close()

    def add_annotation(self, x, y):
        if self.ax_phase_space is not None:
            self.annotation = self.ax_phase_space.text(x, y, f'$N$ = {int(self.t[0])}, $N\\cdot \\nu_z$ = {int(self.t[0])*self.system.nu_z:.2f}', zorder=20000, fontsize='xx-large')

    def add_phase_space_plot(self, pos: Tuple[int, int, int, int], hide_ticks=False) -> Axes:
        ax = self._add_new_subplot(*pos)
        self.label_subplot(ax, self.x_lim, self.p_lim, self.system.x_label, self.system.p_label, hide_ticks)
        self.ax_phase_space = ax
        return ax

    def add_phase_space_scatter(self, **kwargs):
        self.scatter_phase_space = self.ax_phase_space.scatter(self.x[0], self.p[0], zorder=100000, **kwargs)

    def add_potential_plot(self, pos: Tuple[int, int, int, int], hide_ticks=True, **kwargs) -> Axes:
        ax = self._add_new_subplot(*pos)
        self.label_subplot(ax, self.x_lim, self.V_lim, self.system.x_label, self.system.V_label, hide_ticks)
        self.scatter_potential = ax.scatter(self.x[0], self.system.potential(self.x[0]), **kwargs)
        self.ax_potential = ax
        return ax

    def add_x_distribution(self, pos: Tuple[int, int, int, int], nbins=100, **kwargs) -> Axes:
        ax = self._add_new_subplot(*pos)
        self.label_subplot(ax, self.x_lim, (0, 50), self.system.x_label, r'$n$ / $\frac{1}{\mathrm{m}}$')
        bins = np.linspace(*self.x_lim, nbins)
        n, self.bins_x, self.patches_x_distribution = ax.hist(self.x[0], bins, density=True, **kwargs)
        self.ax_x_distribution = ax
        return ax

    def add_p_distribution(self, pos: Tuple[int, int, int, int], nbins=100, **kwargs) -> Axes:
        ax = self._add_new_subplot(*pos)
        self.label_subplot(ax,  (150, 0), self.p_lim, r'$n$', self.system.p_label)
        bins = np.linspace(*self.p_lim, nbins)
        n, self.bins_p, self.patches_p_distribution = ax.hist(self.p[0], bins, density=True, orientation='horizontal', **kwargs)
        self.ax_p_distribution = ax
        return ax

    def add_x_evolution(self, pos: Tuple[int, int, int, int], x_lim: Tuple[float, float] = None, **kwargs) -> Axes:
        ax = self._add_new_subplot(*pos)
        x_lim = self.x_lim if x_lim is None else x_lim
        self.label_subplot(ax, self.t_lim, x_lim, self.system.t_label, self.system.x_label)
        self.line_x_av_evolution = ax.plot(self.t, self.x_av, 'b')[0]
        self.collection_x_std_evolution = ax.fill_between(self.t, self.x_av + self.x_std, self.x_av - self.x_std, color='b', alpha=0.2, **kwargs)
        self.ax_x_evolution = ax
        return ax

    def add_p_evolution(self, pos: Tuple[int, int, int, int], p_lim: Tuple[float, float] = None, **kwargs) -> Axes:
        ax = self._add_new_subplot(*pos)
        p_lim = self.p_lim if p_lim is None else p_lim
        self.label_subplot(ax,  self.t_lim, p_lim, self.system.t_label, self.system.p_label)
        self.line_p_av_evolution = ax.plot(self.t, self.p_av, 'b')[0]
        self.collection_p_std_evolution = ax.fill_between(self.t, self.p_av+self.p_std, self.p_av-self.p_std, color='b', alpha=0.2, **kwargs)
        self.ax_p_evolution = ax
        return ax

    def add_hamiltonian(self, ax, nlevels=20, cmap='terrain', **kwargs):
        x = np.linspace(self.x_lim[0], self.x_lim[1], self.meshgrid_size[0])[:, None]
        y = np.linspace(self.p_lim[0], self.p_lim[1], self.meshgrid_size[1])[None, :]
        X, Y, = np.meshgrid(x, y)
        Z = self.system.hamiltonian(X, Y)
        levels = np.linspace(*self.H_lim, nlevels)
        if cmap is not None:
            cont1 = ax.contourf(X, Y, Z, levels=levels, cmap=cmap, **kwargs)
        else:
            cont1 = None
        cont2 = ax.contour(X, Y, Z, levels=levels, colors='k', linewidths=0.25, **kwargs)
        return cont1, cont2

    def add_potential(self, ax, **kwargs):
        x = np.linspace(self.x_lim[0], self.x_lim, self.meshgrid_size[0])
        z = self.system.potential(x)
        ax.plot(x, z, color='gray', **kwargs)

    def add_contour_legend(self, pos: Tuple[int, int, int, int], cont1, cont2) -> Axes:
        ax = self._add_new_subplot(*pos)
        ax.figure.colorbar(cont1, ax)
        ax.figure.colorbar(cont2, ax, label=self.system.H_label)
        return ax

    def _add_new_subplot(self, row_start: int, col_start: int, row_end: int = None, col_end: int = None) -> Axes:
        if row_end is None:
            row_end = row_start
        if col_end is None:
            col_end = col_start
        gs = GridSpec(self.nrows, self.ncols, self.fig)
        start = (row_start - 1) * self.ncols + col_start - 1
        end = (row_end - 1) * self.ncols + col_end - 1
        ss = SubplotSpec(gs, start, end)
        return self.fig.add_subplot(ss)

    @staticmethod
    def label_subplot(ax: Axes, xlim=None, ylim=None, xlabel=None, ylabel=None, hide_ticks=False) -> None:
        if xlim is not None:
            ax.set_xlim(xlim)
        if ylim is not None:
            ax.set_ylim(ylim)
        ax.set_xlabel(xlabel)
        ax.set_ylabel(ylabel)
        if hide_ticks:
            ax.xaxis.set_ticks([])
            ax.yaxis.set_ticks([])


def plot_filamentation(storage_ring: StorageRing, folder: str, repeatframe=1, subsample=1, show=True):
    animation_plot = AnimationPlot(storage_ring, folder, figsize=(12, 8), nrows=8, ncols=12, x_lim=(-1, 1), p_lim=(-0.07, 0.07), H_lim=(-2e-6, 1e-6), V_lim=(-1e-6, 1e-6))

    # add phase space
    ax_phase_space = animation_plot.add_phase_space_plot(pos=(3, 3, 6, 10))
    # add particles
    animation_plot.add_phase_space_scatter(alpha=0.5, color='k', marker='.', s=1)
    # add contour lines
    cont1, cont2 = animation_plot.add_hamiltonian(ax_phase_space, nlevels=40)
    # add text for showing number of turns
    animation_plot.add_annotation(0.0, -0.068)
    # add colorbar
    animation_plot.add_contour_legend(pos=(1, 11, 6, 12), cont1=cont1, cont2=cont2)

    # animation_plot.add_potential_plot(pos=(6, 2, 6, 11), alpha=0.05)
    # animation_plot.add_potential(animation_plot.ax_potential)

    # add histograms for beam size / energy deviation
    animation_plot.add_x_distribution(pos=(1, 3, 2, 10), nbins=500)
    animation_plot.add_p_distribution(pos=(3, 1, 6, 2), nbins=150)

    # add time evolution of beam size / energy deviation
    animation_plot.add_x_evolution(pos=(7, 2, 7, 12), x_lim=(-0.05, 0.05))
    animation_plot.add_p_evolution(pos=(8, 2, 8, 12), p_lim=(-0.02, 0.02))

    plt.tight_layout()
    animation_plot.animate(folder, subsample=subsample, interval=33, save_video=False, repeatframe=repeatframe, show=show)


def plot_alpha_buckets(storage_ring: StorageRing, folder: str, repeatframe=1, subsample=1, show=True):
    animation_plot = AnimationPlot(storage_ring, folder, figsize=(12, 8), nrows=8, ncols=12, x_lim=(-1, 1), p_lim=(-0.07, 0.07), H_lim=(-1.5e-6, 2e-6), V_lim=(-1e-6, 1e-6))

    # add phase space plot
    ax_phase_space = animation_plot.add_phase_space_plot(pos=(1, 1, 8, 11))
    # add particles
    animation_plot.add_phase_space_scatter(alpha=0.5, color='k', marker='.', s=1)
    # add contour lines
    cont1, cont2 = animation_plot.add_hamiltonian(ax_phase_space, nlevels=40)
    # add text for showing number of turns
    animation_plot.add_annotation(0.0, -0.068)
    # add colorbar
    animation_plot.add_contour_legend(pos=(1, 12, 8, 12), cont1=cont1, cont2=cont2)

    # animation_plot.add_potential_plot(pos=(5, 2, 6, 7), alpha=0.05)
    # animation_plot.add_potential(animation_plot.ax_potential)
    # nimation_plot.add_x_distribution(pos=(1, 3, 1, 5), nbins=100)
    # animation_plot.add_p_distribution(pos=(2, 2, 3, 2), nbins=100)
    # animation_plot.add_x_evolution(pos=(5, 1, 5, 8), x_lim=(-0.05, 0.05))
    # animation_plot.add_p_evolution(pos=(6, 1, 6, 8), p_lim=(-0.02, 0.02))

    plt.tight_layout()
    animation_plot.animate(folder, subsample=subsample, interval=33, save_video=False, repeatframe=repeatframe, show=show)


