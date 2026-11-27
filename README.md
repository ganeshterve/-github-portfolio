# Ganesh Vasant Terve – Simulation Portfolio

Source of my portfolio website, published with GitHub Pages.

**Live site:** https://ganeshterve.github.io/-github-portfolio/

M.Sc. Computational Mechanics of Materials and Structures (COMMAS), University of Stuttgart (expected 04/2027).
Simulation / CAE engineer: FEM, crash simulation, nonlinear computational mechanics.

## Projects

| Project | Tools |
|---|---|
| [Frontal crash simulation with the ViVA OpenHBM F50 female model](projects/crash-hbm.html) | LS-DYNA, LS-PrePost, PIPER |
| [Nonlinear thermo-elasticity with the FEM](projects/thermo-elasticity.html) | FEniCS, Python |
| [2D finite-volume CFD solver](projects/cfd-fvm.html) ([code](code/cfd_fvm_matlab/)) | MATLAB |
| [Automatic loader and unloader for a press machine](projects/press-loader.html) (B.E., IJIRSET 2022) | ANSYS, Arduino |
| [1D nonlinear heat conduction](code/heat_conduction_1d/) | MATLAB |

## Structure

```
index.html          start page
projects/           one page per project
assets/css, img/    style and figures
code/               code samples
docs/               reports, poster and paper (PDF)
```

Plain HTML and CSS, no build step. The workflow in `.github/workflows/static.yml` deploys the repository on every push to `main`.

Contact: [LinkedIn](https://www.linkedin.com/in/ganesh-terve) · ganesh.terve@outlook.com
