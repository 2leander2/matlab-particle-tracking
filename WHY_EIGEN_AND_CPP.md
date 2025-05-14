# Why Rewrite MATLAB Code to C++ with Eigen (and Not Rust)?

This summary gathers the reasons, tradeoffs, and practical arguments collected during the discussion on porting MATLAB workflows to C++ with Eigen, and why alternatives like Rust (ndarray, nalgebra) may not be the best fit for your use case.

---

## Why Move From MATLAB?

- **Performance:** MATLAB is slower than optimized native code (especially for large arrays).
- **Licensing/Cost:** MATLAB is proprietary; C++/Eigen are open-source and free.
- **Deployment:** C++ code integrates easily into existing systems, is portable, and can be compiled anywhere.
- **Control:** C++ offers low-level memory and performance tuning.

---

## Why C++ with Eigen?

### **Unified, Consistent API**

- Eigen supports small, large, 1D, 2D, and 3D arrays with a single, ergonomic syntax.
- No need to change code style or APIs as your array shapes and sizes change.

### **Performance**

- **Small/fixed-size matrices:** Eigen uses stack allocation and SIMD for best-in-class speed.
- **Large/dynamic matrices:** Eigen can use BLAS/LAPACK transparently for huge matrix ops.
- **3D/ND arrays:** Eigen’s Tensor module allows ergonomic slicing and operations on 3D data.
- **Elementwise, slicing, and block operations** are fast and ergonomic.

### **Mature and Well-Supported**

- Eigen is a production-grade, widely-used library with excellent documentation and community support.
- Extensive tutorials and robust testing.

### **Minimal Friction**

- One syntax for all array types and sizes.
- Straightforward integration of BLAS/LAPACK for maximum speed (with or without code changes).
- Easy to write code that is both readable and performant.

---

## Why Not Rust (`ndarray`, `ndarray-linalg`, `nalgebra`)?

### **Ergonomics**

- **ndarray** is great for N-dimensional arrays, but not as fast or ergonomic for small/fixed-size matrices.
- **nalgebra** is excellent for small/fixed-size, but is not ergonomic or idiomatic for large or 3D/ND arrays.
- **No single Rust library** offers Eigen’s unified API and performance across all array shapes and sizes.

### **Performance**

- **ndarray**: Slower than Eigen for small/fixed-size matrices; needs explicit use of `ndarray-linalg` (with BLAS) for large 2D arrays.
- **nalgebra**: Great for 2D, small/fixed; not for large or ND arrays.
- **3D/ND**: Slicing and advanced indexing are much more ergonomic in Eigen than in `nalgebra` (which doesn't natively support ND arrays).

### **Friction**

- In Rust, switching between ndarray and nalgebra is often required for different shapes/sizes—syntax and APIs change.
- Managing BLAS integration, threading, and performance tuning in Rust can require more manual configuration and is less transparent than in Eigen.

### **Ecosystem Maturity**

- Eigen is more mature and tested for scientific computing.
- The Rust scientific ecosystem is growing, but less proven for complex, high-performance, multi-dimensional workflows.

---

## When Might Rust Be Preferable?

- If **memory safety** or **concurrency guarantees** are a top priority.
- For greenfield projects where safety trumps legacy compatibility or raw performance.
- When sticking to only 2D, small/fixed-size, or ND arrays and willing to accept syntax switching.

---

## Summary Table

| Feature                | MATLAB      | C++/Eigen         | Rust/ndarray         | Rust/nalgebra        |
|------------------------|-------------|-------------------|----------------------|----------------------|
| Unified API            | Yes         | Yes               | Partial              | No                   |
| Small/fixed perf.      | OK          | 🟢 Excellent       | 🟡 Not best          | 🟢 Excellent         |
| Large/2D perf.         | Good        | 🟢 Excellent       | 🟡 Needs BLAS crate  | 🟡 Not ideal         |
| 3D/ND support          | Yes         | 🟢 Tensor module   | 🟢 Yes               | ❌ No                |
| Slicing/blocking       | Yes         | 🟢 Ergonomic       | 🟢 Ergonomic         | ❌ Not native        |
| BLAS/LAPACK backend    | Yes         | 🟢 Transparent     | 🟡 Manual            | 🟡 Manual            |
| Syntax friction        | Low         | 🟢 Low             | 🟡 Med/High          | 🟡 Med/High          |
| Ecosystem maturity     | High        | 🟢 High            | 🟡 Growing           | 🟡 Growing           |

---

## **Conclusion**

- **For a codebase with many array shapes and sizes, and a desire for minimal syntax switching and maximum, consistent performance:**  
  **C++ with Eigen is the best fit.**
- Rust is fantastic for certain domains (safety, concurrency), but not yet as unified, ergonomic, or performant (across all array shapes) as Eigen for scientific/numerical work.

---