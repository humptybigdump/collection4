from datetime import datetime
from typing import Tuple, List, Callable
from mpi4py import MPI


from .gather_scatter import GatherScatter
from .element import Element, ElementFactory
from .mesh import Mesh
from .utils import print_on_rank_0

import numpy as np

comm = MPI.COMM_WORLD
rank = comm.Get_rank()


class Solver:
    degree: int
    """Polynomial degree of the GLL scheme"""

    ndim: int
    """Number of dimensions"""

    lgel: Tuple[int, ...]
    """Local to global element map."""

    global_indices: Tuple[List[int], ...]
    """Index map for the direct stiffness summation"""

    all_global_indices: List[List[int]] | None
    """All global indices, only available on rank 0"""

    elements: Tuple[Element, ...]
    """Element map"""

    all_elements: List[Element] | None
    """All elements, only available on rank 0"""

    field_size: float
    """All of the following arrays have size fieldOffset = len(lgel) * degree**ndim"""

    invmm: np.ndarray
    """Inverse mass matrix"""

    gshandle: GatherScatter
    """Handle to perform direct stiffness summation"""

    nelements: int
    """Number of local elements"""

    time: float = 0
    """Current time"""

    timestep: int = 0
    """Current timestep"""

    def __init__(self, mesh: Mesh, degree: int, **kwargs):
        self.kwargs = kwargs
        if "rho" not in kwargs:
            kwargs["rho"] = lambda *_: 1

        self.rho = self.kwargs["rho"]

        self.degree = degree

        gelements = [ElementFactory(i, degree, **kwargs) for i in mesh.elements]
        if comm.Get_size() > len(gelements):
            print_on_rank_0(
                f"Number of MPI ranks {comm.Get_size()} > "
                f"len(elements) {len(gelements)}"
            )
            exit(0)

        if not mesh.check_consistency():
            exit(0)

        global_indices = list(mesh.create_nodemap(self.degree))

        # We keep the global_indices on rank 0 for the purpose of plotting.
        self.all_global_indices = global_indices if rank == 0 else None
        self.all_elements = gelements if rank == 0 else None

        # Decide which elements the current process is responsible for.
        distrib = np.array_split(range(len(gelements)), comm.Get_size())
        # Split the global element array and index arrays
        lgel: List[int] = []
        gind: List[List[int]] = []
        elem: List[Element] = []
        for lg in distrib[rank]:
            lgel.append(lg)
            gind.append(global_indices[lg])
            elem.append(gelements[lg])

        self.lgel = tuple(lgel)
        self.nelements = len(self.lgel)
        self.global_indices = tuple(gind)
        self.elements = tuple(elem)

        # Setup the gather_scatter operation.
        self.gshandle = GatherScatter(np.array(gind, np.uint32).ravel())
        print(self.gshandle)

        # Assign the dimension. We have already asserted that they all have the same
        # dimension.
        self.ndim = self.elements[0].me.ndim
        self.elem_offset: int = (self.degree + 1) ** self.ndim
        self.field_size = self.nelements * self.elem_offset
        # Fill out the x, y, z arrays.
        self.x = np.zeros((self.field_size))
        self.y = np.zeros((self.field_size))

        for i, el in enumerate(self.elements):
            self.x[i * self.elem_offset : (i + 1) * self.elem_offset] = np.real(el.pts)
            self.test = self.x**2

            if self.ndim == 2:
                self.y[i * self.elem_offset : (i + 1) * self.elem_offset] = np.imag(
                    el.pts
                )

                self.test = self.x * self.y

        dx_diff = np.abs(np.diff(self.x))
        min_dx = float(np.min(dx_diff[dx_diff > 1e-10]))
        self.min_dx = comm.allreduce(min_dx, MPI.MIN)

        self.invmm = self.compute_invmm()

        pass

    def compute_invmm(self) -> np.ndarray:
        """Compute the inverse mass matrix (shape nelements * 1), with direct stiffness
        summation"""
        m = np.zeros(self.field_size)
        offset = self.elem_offset

        # m[i*offset:(i+1)*offset] contains the diagonal entries of the local mass
        # matrix for (local) element i.
        # The addition of the mass matrix entries for shared nodes is handled by
        # self.gshandle(m).

        # TODO: Your code here

        return self.gshandle(m)

    def run(self):
        pass

    def run_timestep(self):
        pass


class WaveEquationSolver(Solver):
    forcing: Callable = lambda x, y, z, t: 1
    """Forcing vector"""
    ic: Callable = lambda x, y, z: 0
    """Initial condition"""

    def __init__(
        self,
        mesh: Mesh,
        degree: int,
        forcing: Callable = None,
        ic: Callable = None,
        **kwargs,
    ):
        if "mu" not in kwargs:
            kwargs["mu"] = lambda *_: 1
        self.mu = kwargs["mu"]

        self.forcing = forcing
        self.ic = ic

        super().__init__(mesh, degree, **kwargs)
        self.u = ic(self.x, self.y, None)
        self.u_old = ic(self.x, self.y, None)

        eps = 0.1  # CFL number
        if self.ndim == 1:
            pts = self.x
            dx = self.min_dx
        else:
            pts = self.x + self.y * 1j
            dx = comm.allreduce(min([np.min(e.jac) for e in self.elements]), MPI.MIN)
        maxu = comm.allreduce(np.sqrt(np.min(self.mu(pts) / self.rho(pts))), MPI.MIN)

        self.dt = eps * dx / maxu  # Global time step
        self.forcing_operator = self.compute_forcing_operator()

    def compute_forcing_operator(self) -> np.ndarray:
        """Compute the inverse mass matrix (shape nelements * 1)"""
        m = np.zeros(self.field_size)
        offset = self.elem_offset

        for i, e in enumerate(self.elements):
            m[i * offset : (i + 1) * offset] = e.jac * e.weights

        return m

    def run_timestep(self):
        # Compute the (assembled) forcing
        f = self.gshandle(
            self.forcing_operator * self.forcing(self.x, self.y, None, self.time)
        )
        # TODO: Your code here (for each ellipsis ...)
        # Compute K * u (using element.stiffness for each element in self.elements),
        # and then assemble the result with self.gshandle(Ku)
        ...
        # Compute the right hand side
        ...
        # Perform explicit time integration using the rhs, self.u and self.u_old
        ...

        # Swap arrays
        self.u, self.u_old = u_new, self.u

        self.time += self.dt
        self.timestep += 1

    def run(self, tmax, callback):
        print_on_rank_0(f"Timestepping to time {tmax}")
        callback(self.u, self.time, self.timestep)
        while self.time < tmax:
            start = datetime.now()
            print_on_rank_0(
                f"step = {self.timestep}, t = {self.time}, dt ={self.dt}", end=""
            )
            self.run_timestep()

            callback(self.u, self.time, self.timestep)

            solution = datetime.now()
            print_on_rank_0(
                f", tstep for solution = {(solution - start).total_seconds():.2e}",
                end="",
            )
            self.monitor()

    def monitor(self):
        print_on_rank_0(
            f", min(u) = {comm.allreduce(np.min(self.u), MPI.MIN)}, max(u) = {comm.allreduce(np.max(self.u), MPI.MAX)}"
        )
