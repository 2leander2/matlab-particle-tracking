# NUMERICAL_ERRORS.md

# Numerical Precision Discrepancies Between IDL and MATLAB Implementations

## Introduction

This document details known numerical discrepancies between the original IDL particle tracking routines and our MATLAB reimplementation. These differences arise from subtle variations in how IDL and MATLAB handle numerical operations, type casting, and certain algorithmic implementations. Understanding these discrepancies is crucial for ensuring reproducibility and validating the MATLAB implementation against the established IDL codebase.

## Summary of Issues

Three primary sources of numerical differences have been identified:

1. **Array Summation in `bpass3d`**: Differences in how large `uint16` arrays are summed
2. **Byte Scaling in `feature3d`**: Variations in how image data is normalized and cast to 8-bit values
3. **Sort Algorithm in `feature3d`**: Different behavior with duplicate values affecting feature detection

## Detailed Analysis

### 1. Array Summation in `bpass3d`

**Native IDL function:** `sum`  
**Used in:** Line 101 in `bpass3d.m`, Line 130 in `bpass3d.pro`

**Cause:**  
IDL implicitly casts `uint16` values to `single` precision before summation, while MATLAB uses different internal handling. This becomes numerically significant when summing large arrays with values approaching the upper limits of `uint16` range. The discrepancy results in differences of exactly ±32 in the calculated average values.

**Impact:**  
Minor impact on overall output of the `bpass3d` function. Testing shows hybrid errors in ranges of tenths to a few percentage points across the processed volume. See `COMPARISONS.md` for detailed analysis using `compareVolumesWithTolerance.m`.

**Possible Solution:**  
Examine the IDL binary implementation and manually recreate the exact summation behavior in MATLAB, including any internal rounding operations.

### 2. Byte Scaling in `feature3d`

**Native IDL function:** `bytscl`  
**Used in:** Line 181 in `feature3d.m`, Line 151 in `feature3d.pro`

**Cause:**  
IDL's `bytscl` function documentation lacks precise details about internal precision and rounding methods used during scaling. Neither MATLAB's double nor single precision implementations perfectly reproduce IDL's behavior. The discrepancies likely arise from differences in how floating-point values are rounded before being cast to `uint8`.

**Impact:**  
Still being quantified. Since this function affects feature detection thresholding, differences may propagate to feature identification results.

**Possible Solution:**  
Analyze the IDL binary implementation to precisely determine how scaling and rounding are performed, then implement an exact replica in MATLAB.

### 3. Sort Algorithm in `feature3d`

**Native IDL function:** `sort`  
**Used in:** Line 211 in `feature3d.m`, Line 179 in `feature3d.pro`

**Cause:**  
IDL uses an unstable `qsort` algorithm that produces different ordering of identical values compared to MATLAB's `sort` algorithm. This affects the order in which candidate points are processed during feature detection. Since the feature detection algorithm suppresses nearby pixels after identifying a local maximum, the order of processing directly impacts which local maxima are identified.

**Impact:**  
Still being quantified. May result in slightly different particles being detected when multiple candidates have identical intensity values.

**Possible Solution:**  
Implement a custom `idlSort` function that reproduces IDL's unstable `qsort` behavior, with special attention to handling of duplicate values.

## Conclusion

While these numerical discrepancies are generally minor for most applications, they can affect precise replication of IDL results. For applications requiring exact numerical equivalence between the implementations, the suggested solutions should be explored. For standard particle tracking applications, the existing MATLAB implementation provides comparable results with improved performance.

Future work will focus on quantifying the impact of these discrepancies on end-to-end tracking results and implementing the suggested fixes where necessary.