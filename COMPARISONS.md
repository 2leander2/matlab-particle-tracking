# Comparison Algorithms: MATLAB vs. IDL Particle Tracking

This document describes the scientific methodology and algorithms used to quantitatively compare the MATLAB reimplementation of particle tracking routines with the original IDL code. The goal is to ensure functional and numerical equivalence, identify sources of discrepancy, and provide reproducible metrics for validation.

---

## 1. Overview of Comparison Strategies

Particle tracking routines involve multi-stage numerical processing of multidimensional image data. To rigorously compare MATLAB and IDL outputs, we employ a suite of algorithms tailored to the data type and scientific context:

- **Volume Comparison:** For 3D image stacks and intermediate results.
- **Feature Comparison:** For unordered sets of detected particle coordinates.
- **Runtime Comparison:** For benchmarking performance.

Each algorithm is designed to be robust to floating-point noise, platform differences, and minor implementation details, while remaining sensitive to scientifically meaningful discrepancies.

---

## 2. Volume Comparison: Hybrid Absolute-Relative Error

### Rationale

Direct elementwise comparison of floating-point arrays is unreliable due to platform-dependent rounding and scaling. Instead, we use a **hybrid absolute-relative error model**:

- **Absolute error** is appropriate for small-magnitude values.
- **Relative error** is more meaningful for large-magnitude values.

### Algorithm

Given two 3D arrays, `actual` and `expected`, and a user-defined tolerance `tol`:

1. **Compute absolute error:**  
   $$
   E_{\text{abs}} = |A - E|
   $$

2. **Compute relative error:**  
   $$
   E_{\text{rel}} = \frac{|A - E|}{|E| + \epsilon}
   $$
   where $\epsilon$ is a small constant to avoid division by zero.

3. **Determine threshold:**  
   - Compute the dynamic range of `expected`.
   - Use absolute error when $|E| < \text{threshold}$, relative error otherwise.

4. **Hybrid error volume:**  
   - For each voxel, select absolute or relative error as above.

5. **Aggregate metrics:**  
   - **Maximum hybrid error**
   - **Boolean flag:** All errors $\leq$ `tol`?

6. **Visualization:**  
   - Optionally, display the error volume using a nonlinear mapping for interpretability.

**Reference:** See `compareVolumesWithTolerance.m`.

---

## 3. Feature Comparison: Greedy Relative-Tolerance Matching

### Rationale

Particle features are detected as unordered sets of 3D coordinates. Direct indexwise comparison is invalid due to possible reordering. We use a **greedy matching algorithm** based on maximum relative error per feature.

### Algorithm

Given two sets of features, `actual` and `expected` (each a 3×N matrix):

1. **Index normalization:**  
   - Adjust for MATLAB/IDL indexing differences (e.g., 0-based vs. 1-based).

2. **For each feature in `actual`:**
   - Compute the relative error to all unmatched features in `expected`.
   - Assign to the unmatched feature with the smallest maximum relative error (across dimensions).
   - If the error is $\leq$ tolerance, mark as matched.

3. **Metrics:**  
   - **Percent matched:** Fraction of features matched within tolerance.
   - **Maximum relative error** among matches.

**Reference:** See `compareFeatures.m`.

---

## 4. Scalar/Vector Comparison: Relative Error

For scalar or vector outputs (e.g., summary statistics), we use standard relative error:

$$
E_{\text{rel}} = \frac{|A - E|}{|E| + \epsilon}
$$

A result is considered equivalent if all elements satisfy $E_{\text{rel}} \leq \text{tolerance}$.

**Reference:** See `compareWithTolerance.m`.

---

## 5. Runtime Comparison

To assess performance, we measure wall-clock runtimes of equivalent MATLAB and IDL routines under identical conditions. This is done using MATLAB's `tic`/`toc` and analogous IDL timing, ensuring that all pre- and post-processing steps are included.

**Reference:** See `compareRuntimes.m`.

---

## 6. Scientific Considerations

- **Tolerance Selection:**  
  Tolerances are chosen based on empirical analysis of floating-point noise, platform differences, and the scientific significance of errors (see `NUMERICAL_ERRORS.md`).

- **Reproducibility:**  
  All comparison functions are deterministic and can be run on new data to verify equivalence.

- **Visualization:**  
  Error volumes and feature matches can be visualized to aid interpretation and debugging.

---

## 7. References

---
// TODO: Add references for the algorithms and file links
