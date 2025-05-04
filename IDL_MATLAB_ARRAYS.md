# IDL–MATLAB Array Construction and Access Patterns

## Overview

This document provides a practical comparison of array construction and access patterns between **IDL** and **MATLAB**, focusing on their use within the `idlBridge` interface. It is intended as a reference for developers working with both languages, especially when exchanging data via HDF5 files.

---

## Memory Layout and Data Exchange

- **IDL** and **MATLAB** both use **column-major** (Fortran-style) memory ordering for arrays.
- **HDF5** (used for data exchange in `idlBridge`) uses **row-major** (C-style) ordering.
- Both IDL and MATLAB handle the conversion between their internal column-major format and HDF5's row-major format automatically when reading/writing HDF5 files. No manual transposition is needed.

---

## Summary Table

| Purpose         | IDL Example                                                      | IDL Shape   | MATLAB Example                                    | MATLAB Shape   |
|-----------------|------------------------------------------------------------------|-------------|---------------------------------------------------|----------------|
| Row vector      | `x = [[1], [2], [3]]`                                           | 1 x 3       | `x = [1, 2, 3];`                                  | 1 x 3          |
| Column vector   | `x = [1, 2, 3]`                                                 | 3 x 1       | `x = [1; 2; 3];`                                  | 3 x 1          |
| Row vector (fltarr/zeros)   | `x = fltarr(1, 3)`                                  | 1 x 3       | `x = zeros(1, 3);`                                | 1 x 3          |
| Column vector (fltarr/zeros)| `x = fltarr(3, 1)` or `x = fltarr(3)`                | 3 x 1       | `x = zeros(3, 1);`                                | 3 x 1          |
| Matrix (4x3)    | `x = [[1, 4, 7, 10], [2, 5, 8, 11], [3, 6, 9, 12]]`             | 4 x 3       | `x = [1, 2, 3; 4, 5, 6; 7, 8, 9; 10, 11, 12];`    | 4 x 3          |
| Matrix (3x4)    | `x = [[1, 2, 3], [4, 5, 6], [7, 8, 9], [10, 11, 12]]`           | 3 x 4       | `x = [1, 4, 7, 10; 2, 5, 8, 11; 3, 6, 9, 12];`    | 3 x 4          |
| Matrix (fltarr/zeros) | `x = fltarr(3, 2)`                                        | 3 x 2       | `x = zeros(3, 2);`                                | 3 x 2          |
| ND array        | `x = fltarr(1, 2, 3)`                                           | 1 x 2 x 3   | `x = zeros(1, 2, 3);`                             | 1 x 2 x 3      |
| **Beware!**     | `x = fltarr(3)` (column vector)                                 | 3 x 1       | `x = zeros(3);` (square matrix, not a vector!)    | 3 x 3          |

---

## Direct Comparison: Array Construction and Access

**Note:**  
In both IDL and MATLAB, arrays are described as MxN, where **M = number of rows** and **N = number of columns**. Indexing is **0-based** in IDL and **1-based** in MATLAB and the literal syntax for constructing arrays differs, especially for vectors.

### 1. 1D Vectors

**Row vector**

IDL:
```
x = [[1], [2], [3]]
print, x[1]           ; OUTPUT: 2
print, size(x, /dimensions) ; OUTPUT: 1   3
```
MATLAB:
```
x = [1, 2, 3];
disp(x(2))            % OUTPUT: 2
disp(size(x))         % OUTPUT: 1   3
```

**Column vector**

IDL:
```
x = [1, 2, 3]
print, x[1]           ; OUTPUT: 2
print, size(x, /dimensions) ; OUTPUT: 3
```
MATLAB:
```
x = [1; 2; 3];
disp(x(2))            % OUTPUT: 2
disp(size(x))         % OUTPUT: 3   1
```

**Row/column vector using fltarr/zeros**

IDL:
```
x = fltarr(1, 3)
print, size(x, /dimensions) ; OUTPUT: 1   3

x = fltarr(3, 1)
print, size(x, /dimensions) ; OUTPUT: 3   1

x = fltarr(3)
print, size(x, /dimensions) ; OUTPUT: 3
```
MATLAB:
```
x = zeros(1, 3);
disp(size(x))         % OUTPUT: 1   3

x = zeros(3, 1);
disp(size(x))         % OUTPUT: 3   1

x = zeros(3);
disp(size(x))         % OUTPUT: 3   3   % (NOT a vector!)
```

---

### 2. 2D Matrices

**4x3 matrix**

IDL:
```
x = [[1, 4, 7, 10], [2, 5, 8, 11], [3, 6, 9, 12]]
print, x[0, 1]        ; OUTPUT: 2
print, size(x, /dimensions) ; OUTPUT: 4   3
```
MATLAB:
```
x = [1, 2, 3; 4, 5, 6; 7, 8, 9; 10, 11, 12];
disp(x(1, 2))         % OUTPUT: 2
disp(size(x))         % OUTPUT: 4   3
```

**3x4 matrix**

IDL:
```
x = [[1, 2, 3], [4, 5, 6], [7, 8, 9], [10, 11, 12]]
print, x[1, 2]        ; OUTPUT: 8
print, size(x, /dimensions) ; OUTPUT: 3   4
```
MATLAB:
```
x = [1, 4, 7, 10; 2, 5, 8, 11; 3, 6, 9, 12];
disp(x(2, 3))         % OUTPUT: 8
disp(size(x))         % OUTPUT: 3   4
```

**Matrix using fltarr/zeros**

IDL:
```
x = fltarr(3, 2)
print, size(x, /dimensions) ; OUTPUT: 3   2
```
MATLAB:
```
x = zeros(3, 2);
disp(size(x))         % OUTPUT: 3   2
```

---

### 3. ND Arrays (N > 2)

**1x2x3 array**

IDL:
```
x = fltarr(1, 2, 3)
print, size(x, /dimensions) ; OUTPUT: 1   2   3
```
MATLAB:
```
x = zeros(1, 2, 3);
disp(size(x))         % OUTPUT: 1   2   3
```

---

## Key Differences and Pitfalls

- **Vector Construction:**  
  - In IDL, `[1, 2, 3]` creates a 3x1 vector (column), while in MATLAB, `[1, 2, 3]` creates a 1x3 vector (row).
  - In MATLAB, `[1; 2; 3]` creates a 3x1 column vector.
- **Matrix Construction:**  
  - Both languages use the first dimension as rows and the second as columns, but the literal syntax differs.
- **Array Initialization:**  
  - In MATLAB, `zeros(3)` creates a 3x3 matrix (not a vector!). Use `zeros(3,1)` or `zeros(1,3)` for vectors.
- **Indexing:**  
  - MATLAB uses **1-based** indexing, while IDL uses **0-based** indexing. Be cautious when accessing elements across languages.
- **HDF5 Exchange:**  
  - No manual transposition is needed when exchanging arrays between IDL and MATLAB via HDF5; both handle the conversion internally.

---

## Practical Notes for `idlBridge` Users

- When passing arrays between MATLAB and IDL via the `idlBridge`, construct your arrays as you normally would in each language.
- Be mindful of the vector/matrix construction differences, especially for 1D arrays.
- For 2D and ND arrays, both languages are compatible in terms of shape and memory layout when using HDF5 as an exchange format.

---

**References:**
- [IDL Documentation](https://www.nv5geospatialsoftware.com/docs/Array_Subscript_Ranges.html)
- [MATLAB Documentation](https://www.mathworks.com/help/matlab/math/array-indexing.html)
- [HDF5 Documentation](https://support.hdfgroup.org/documentation/hdf5-docs/advanced_topics/chunking_in_hdf5.html)
