# 2D finite-volume CFD solver (MATLAB)

Homework code from the course *Applied CFD 1*, University of Stuttgart, written together with Muhammad Hamza.
Everything is written from scratch on a structured 2D grid: no toolbox, only sparse matrices and MATLAB's direct solver.

| File | Case |
|---|---|
| `homework_3_assignment_1_Terve.m` | Oil spill: transient advection–diffusion of an oil mass fraction with a circular source and a time-varying cross flow |
| `homework_3_assignment_2_Terve.m` | Pure advection of a step profile along x (no diffusion) |
| `homework_3_assignment_3_Terve.m` | Pure advection at 45° to the grid, 100 × 100 cells |
| `homework_4_assignment_1_Terve.m` | Lid-driven cavity, 0.1 m × 0.1 m, lid speed 0.1 m/s, ν = 1.8·10⁻⁵ m²/s (Re ≈ 560), 30 × 30 cells |
| `homework_4_assignment_2_Terve.m` | Jet entering a closed box through the middle of the left wall (0.1 m/s), pressure outlet on the right, 50 × 50 cells |
| `homework_4_assignment_3_Terve.m` | Same jet with a transported temperature field |

## Method

- Cell-centred finite volumes, implicit Euler in time
- Convection with first-order upwind, diffusion with central differences
- Fixed-value and zero-gradient boundary conditions per face
- Homework 4: incompressible Navier–Stokes on a collocated grid with a PIMPLE-type pressure–velocity coupling
  (outer momentum correctors plus inner pressure correctors, H/A interpolation of the momentum matrix)

## Run

Open a file in MATLAB and run it. The field is plotted live while the solver steps in time.
