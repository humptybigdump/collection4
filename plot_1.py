from typing import List, Tuple, Sequence

import numpy as np
import matplotlib.pyplot as plt
import matplotlib.tri as tri

from mpi4py import MPI

from .gather_scatter import gatherv_helper
from .solver import Solver
from .element import LinearElement

comm = MPI.COMM_WORLD


def plot_field(
    solver: Solver, data: np.ndarray, fig: plt.Figure | None = None, **kwargs
) -> plt.Figure | None:
    """Plots a field by first gathering the data from all nodes
    (the mesh and nodemap is already fully present on rank 0).
    Returns the figure object. For 2D, tricontourf; for 1D, normal line plot.
    kwargs are passed to the plotting commands."""
    alldata = gatherv_helper(data, individual=False)
    allx = gatherv_helper(solver.x, individual=False)

    if fig is None:
        fig = plt.figure()
    if solver.ndim == 2:
        ally = gatherv_helper(solver.y, individual=False)
        if comm.rank == 0:
            assert alldata is not None
            assert allx is not None
            assert ally is not None
            plot_2d_field(solver, allx, ally, alldata, fig, **kwargs)
    if solver.ndim == 1:
        if comm.rank == 0:
            assert alldata is not None
            assert allx is not None
            plot_1d_field(solver, allx, alldata, fig, **kwargs)

    # Wait until plotting is complete before continuing.
    comm.Barrier()
    return fig


def plot_1d_field(
    solver: Solver, allx: np.ndarray, alldata: np.ndarray, fig: plt.Figure, **kwargs
) -> None:
    """Plots a 1D field specified by alldata on allx. Should only be called on rank 0"""

    assert solver.all_global_indices is not None
    assert solver.all_elements is not None

    ax = fig.gca()
    # Plot the nodal values

    color = kwargs.pop("color", next(ax._get_lines.prop_cycler))["color"]
    label = kwargs.pop("label", None)

    # Plot the interpolation polynomial
    for eli, element in enumerate(solver.all_elements):
        assert isinstance(element, LinearElement)
        # On which points do we compute the interpolation?
        xps = np.linspace(-1, 1, kwargs.get("oversampling", 50), endpoint=True)
        transformed_x = element.me.trans(xps)
        data = alldata[eli * solver.elem_offset : (eli + 1) * solver.elem_offset]

        yps = 0
        for i in range(solver.elem_offset):
            p = 1
            for j in range(solver.elem_offset):
                if i != j:
                    p *= (xps - element.r[j]) / (element.r[i] - element.r[j])
            yps += p * data[i]

        plt.plot(transformed_x, yps, color=color)

    # Add a label that contains both the points and the line in the correct color
    ax.plot(allx, alldata, ".", color=color, **kwargs)
    if label is not None:
        plt.plot(np.NaN, np.NaN, color=color, marker=".", label=label)


def quads_to_tris(quads: Sequence[Tuple[int, int, int, int]]):
    """Converts a list of quadrilaterals into a list of triangles, given their
    indices"""
    return [f for i in quads for f in [(i[0], i[1], i[2]), (i[2], i[3], i[0])]]


def plot_mesh(
    ax: plt.Axes,
    nodes_x: np.ndarray,
    nodes_y: np.ndarray,
    elements: Sequence[Tuple[int, ...]],
    thickness=0.5,
):
    """Plots a mesh of elements"""
    for element in elements:
        ax.fill(
            nodes_x[(element,)],
            nodes_y[(element,)],
            edgecolor="black",
            fill=False,
            linewidth=thickness,
        )


def plot_2d_field(
    solver: Solver,
    allx: np.ndarray,
    ally: np.ndarray,
    alldata: np.ndarray,
    fig: plt.Figure,
    **kwargs
) -> None:
    """Plots a 2D field specified by alldata on allx and ally.
    Should only be called on rank 0"""
    assert solver.all_global_indices is not None
    assert solver.all_elements is not None

    ax = fig.gca()

    l2g = [i for sublist in solver.all_global_indices for i in sublist]

    # compute global nodal values from given local values in all elements
    # Data on shared nodes is averaged by the below procedure
    # (should be identical anyway)
    nodal_values = np.bincount(l2g, weights=alldata) / np.bincount(l2g)
    nodes_x = np.bincount(l2g, weights=allx) / np.bincount(l2g)
    nodes_y = np.bincount(l2g, weights=ally) / np.bincount(l2g)

    # create a quad for each subregion of the element
    elements: List[Tuple[int, int, int, int]] = []
    top_elements: List[Tuple[int, int, int, int]] = []

    p2i = lambda ix, iy: iy * (solver.degree + 1) + ix
    for lnodes in list(solver.all_global_indices):
        for ix in range(solver.degree):
            for iy in range(solver.degree):
                elements.append(
                    (
                        lnodes[p2i(ix, iy)],
                        lnodes[p2i(ix + 1, iy)],
                        lnodes[p2i(ix + 1, iy + 1)],
                        lnodes[p2i(ix, iy + 1)],
                    )
                )
        top_elements.append(
            (
                lnodes[0],
                lnodes[solver.degree],
                lnodes[solver.degree * (solver.degree + 2)],
                lnodes[solver.degree * (solver.degree + 1)],
            )
        )

    tris = quads_to_tris(elements)

    # create an unstructured triangular grid instance
    triangulation = tri.Triangulation(nodes_x, nodes_y, tris)

    minorgrid = kwargs.pop("minorgrid", 0.5)
    majorgrid = kwargs.pop("majorgrid", 1.5)

    # plot the contours
    tcf = ax.tripcolor(triangulation, nodal_values, shading="gouraud", **kwargs)

    # plot the mesh on top
    plot_mesh(ax, nodes_x, nodes_y, elements, minorgrid)
    plot_mesh(ax, nodes_x, nodes_y, top_elements, majorgrid)

    # show
    fig.colorbar(tcf)
