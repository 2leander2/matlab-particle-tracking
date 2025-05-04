# Style Guide

This document outlines the coding standards and conventions used in this project to ensure consistency, readability, and compatibility with the original IDL particle tracking codebase.

---

## Style Enforcement

Rather than manual convention enforcement, this project uses automated tools to ensure code quality and consistency:

- **MATLAB's MLint**: Built-in MATLAB tool for code analysis and style checking
- **MISS_HIT**: External quality tools for MATLAB providing:
  - `mh_style`: Style enforcement and auto-formatting
  - `mh_lint`: Code quality and consistency checks

All style settings are defined in the `miss_hit.cfg` file at the root of the project. This configuration file controls indentation, naming conventions, line length, and other style parameters.

---

## IDL to MATLAB Transition

- **Variable names**: 
  - During development: Mirror IDL variable names for easy cross-referencing and debugging.
  - After test verification: Variables should follow `camelBack` style consistently.

- **Refactoring policy**:
  - Code should remain **numerically faithful** to the IDL version.
  - Once a function passes all tests in `src/tests`, it **may be refactored** or optimized, as long as it still passes all validation checks.

---

## Function Documentation

All tested and production-ready functions must begin with a standardized MATLAB-style comment block with a **75-width** wrapping for documentation. Here's the required format:

```matlab
% FUNCTIONNAME  One-line summary of what the function does.
%
%   (output = )FUNCTIONNAME(ARG1, ARG2, ...) performs [action] using [inputs].
%   Additional context goes here, describing behavior, requirements,
%   and notes that clarify how the function works.
%
%   Inputs:
%       input1 - Description of the first input.
%       input2 - Description of the second input.
%
%   Outputs:
%       output - Description of the output.
%
%   Example:
%       result = functionName(5, 10);
%
%   See also RELATEDFUNCTION1, RELATEDFUNCTION2
```
// TODO: Add references for the algorithms and file links
