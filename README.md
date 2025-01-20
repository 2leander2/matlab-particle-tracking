# MATLAB particle tracking (2D/3D)

## About
TODO

## Running

### Working directory
This project requires the MATLAB working directory to be set to the directory where the file is being executed. So if you're trying to execute the **src/tests/testReadVteyeTiff.m** for example, the have to change the current directory to **src/tests**. For the **src/main.m** file, the directory has to be set to **src**.

### Dependencies

This project requires [Bio-Formats Toolbox](https://www.openmicroscopy.org/bio-formats/downloads/) to be added to the MATLAB path.

## Project structure
```
matlab-particle-tracking
├───/data                   % Raw data, results 
│    └───/raw_tiff_stacks   % Raw .tiff stacks used by the program 
└───/src                    % Source code directory
     ├───/functions         % Custom functions
     ├───/tests             % Custom functions
     └───main.m             % Entry point
```

## Runtime results

### Ryzen 9 5900X 12-Core @ 3.7 GHz, RTX 3060 12 GB, 128 GB RAM

MATLAB average runtime: 4.3212 seconds
IDL average runtime: 6.8137 seconds

**~ 37% Performance increase**