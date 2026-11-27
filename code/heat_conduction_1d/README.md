# 1D transient heat conduction with temperature-dependent diffusivity (MATLAB)

A small explicit solver for a 1 m plate between 400 K (left) and 300 K (right).

- Thermal diffusivity depends on temperature: `alpha = 1e-5 * (T/350)^5` m²/s
- Interior nodes are updated with face-averaged diffusivities, i.e. a conservative finite-volume / finite-difference stencil
- Starts from a Gaussian temperature bump, steps to t = 50 000 s with dt = 20 s
- The result is plotted live against the exact steady-state solution `T = 400 (1 − 0.822 x)^(1/6)`

Run it in MATLAB:

```matlab
heat_conduction_1d
```

The 2D SIMPLE/PISO/PIMPLE flow solver described on the portfolio page is a separate code.
