# MATLAB particle tracking (2D/3D) ![status](https://img.shields.io/badge/status-in_development-yellow)

## About

This project is a full MATLAB implementation of the well-established [IDL 3D particle tracking routines](https://faculty.college.emory.edu/sites/weeks/idl/index.html) originally developed by John Crocker, David Grier, and Eric Weeks (Emory University). The goal is to provide a functionally equivalent, numerically identical, modern, and fully documented translation of the original IDL code, enabling particle detection and tracking in both 2D and 3D image data.

This MATLAB reimplementation is being developed as part of research conducted with the **Soft Matter Work Group** at **Heinrich Heine University Düsseldorf (HHU)**. The project reflects a commitment to open, reproducible science and aims to make these foundational algorithms accessible to a wider scientific community through the MATLAB ecosystem.

## Running

### Working directory
This project requires the MATLAB working directory to be set to the directory where the file is being executed. So if you're trying to execute the **src/tests/testReadVteyeTiff.m** for example, the have to change the current directory to **src/tests**. For the **src/main.m** file, the directory has to be set to **src**.

### Dependencies

This project requires [Bio-Formats Toolbox](https://www.openmicroscopy.org/bio-formats/downloads/) to be added to the MATLAB path.

## Project structure
```
matlab-particle-tracking
├───data                   % Raw data and cached features
│   ├───cached_features       % Processed features from raw data
│   └───tiff_stacks           % Raw .tiff stacks used for feature-finding
├───idl_routines           % External IDL routines
└───src                    % Source code
    ├───functions          % Custom MATLAB functions
    │   ├───comparison         % Functions for comparing results
    │   ├───idlBridge          % Interface between MATLAB and IDL
    │   ├───idlNative          % IDL-native reimplementations
    │   ├───tracking           % Particle tracking logic
    │   └───utils              % Utility/helper functions
    └───tests              % Tests for verifying numerical accuracy
```

## Runtime results

### Ryzen 9 5900X 12-Core @ 3.7 GHz, RTX 3060 12 GB, 128 GB RAM

MATLAB average runtime: 4.3212 seconds
IDL average runtime: 6.8137 seconds

**~37% Performance increase**

### Acknowledgment

This project was developed with the assistance of [ChatGPT](https://openai.com/chatgpt) and [GitHub Copilot](https://github.com/features/copilot).
