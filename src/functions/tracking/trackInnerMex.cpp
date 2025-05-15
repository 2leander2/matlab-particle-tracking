#include "mex.h"
#include <vector>
#include <cstdio>
#include <algorithm>

// Helper for squared euclidean distance
template<typename T>
inline double dist2(const T* a, const T* b, int dim) {
    double d = 0;
    for (int i = 0; i < dim; ++i)
        d += (a[i] - b[i]) * (a[i] - b[i]);
    return d;
}

void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
    // Inputs:
    // [0] m: scalar (int32)
    // [1] n: scalar (int32)
    // [2] xyi:   dim x m (double)
    // [3] pos:   dim x n (double)
    // [4] scube: ? x 1 (int32)
    // [5] spos:  n x 1 (int32)
    // [6] nblocks: scalar (int32)
    // [7] strt:  nblocks x 1 (int16)
    // [8] fnsh:  nblocks x 1 (int16)
    // [9] isort: m x 1 (int32)
    // [10] maxdisq: scalar (single)
    // Outputs:
    // [0] rowtot: n x 1 int32
    // [1] coltot: m x 1 int32
    // [2] which1: n x 1 int32

    // Get pointers and sizes
    mwSize m   = (mwSize)*(int32_T*)mxGetData(prhs[0]);
    mwSize n   = (mwSize)*(int32_T*)mxGetData(prhs[1]);
    mwSize dim = mxGetM(prhs[2]);
    mwSize scube_len = mxGetM(prhs[4]);
    mwSize nblocks = (mwSize)*(int32_T*)mxGetData(prhs[6]);

    const double* xyi = mxGetPr(prhs[2]);
    const double* pos = mxGetPr(prhs[3]);
    const int32_T* scube = (int32_T*)mxGetData(prhs[4]);
    const int32_T* spos = (int32_T*)mxGetData(prhs[5]);
    const int16_T* strt = (int16_T*)mxGetData(prhs[7]);
    const int16_T* fnsh = (int16_T*)mxGetData(prhs[8]);
    const int32_T* isort = (int32_T*)mxGetData(prhs[9]);
    const float maxdisq = mxGetScalar(prhs[10]);

    // Outputs
    plhs[0] = mxCreateNumericMatrix(n, 1, mxINT32_CLASS, mxREAL);
    plhs[1] = mxCreateNumericMatrix(m, 1, mxINT32_CLASS, mxREAL);
    plhs[2] = mxCreateNumericMatrix(n, 1, mxINT32_CLASS, mxREAL);
    int32_T* rowtot = (int32_T*)mxGetData(plhs[0]);
    int32_T* coltot = (int32_T*)mxGetData(plhs[1]);
    int32_T* which1 = (int32_T*)mxGetData(plhs[2]);

    std::fill(rowtot, rowtot + n, 0);
    std::fill(coltot, coltot + m, 0);
    std::fill(which1, which1 + n, 0);

    // Temporary map buffer, can be at most m
    std::vector<int32_T> map(m);

    // Main loop
    for (mwSize j = 0; j < n; ++j)
    {
        std::vector<int32_T> s(scube_len);
        for (mwSize i = 0; i < scube_len; ++i)
            s[i] = (scube[i] + spos[j] - 1) % nblocks + 1;

        // Find where strt(s) ~= 0
        std::vector<mwSize> w;
        for (mwSize i = 0; i < scube_len; ++i)
            if (strt[s[i] - 1] != 0) // s is 1-based
                w.push_back(i);

        mwSize ngood = w.size();
        if (ngood > 0)
        {
            // s = s(w)
            std::vector<int32_T> s_good(ngood);
            for (mwSize i = 0; i < ngood; ++i)
                s_good[i] = s[w[i]];

            // maplen = sum(fnsh(s)-strt(s)+1)
            mwSize maplen = 0;
            for (mwSize i = 0; i < ngood; ++i)
                maplen += fnsh[s_good[i] - 1] - strt[s_good[i] - 1] + 1;

            mwSize currentPos = 0;
            for (mwSize k = 0; k < ngood; ++k)
            {
                int16_T start = strt[s_good[k] - 1];
                int16_T end = fnsh[s_good[k] - 1];
                for (int16_T idx = start; idx <= end; ++idx)
                    map[currentPos++] = isort[idx - 1]; // isort is 1-based
            }
            // mapidx = map(1:currentPos)
            mwSize mapidx_len = currentPos;

            // diffs = xyi(:, mapidx) - pos(:,j)
            // distq = sum(diffs.^2, 1)'
            std::vector<double> distq(mapidx_len);
            for (mwSize q = 0; q < mapidx_len; ++q)
            {
                mwSize idx = map[q] - 1; // 1-based
                distq[q] = dist2(xyi + idx * dim, pos + j * dim, dim);
            }

            // ltmax = distq < maxdisq
            std::vector<mwSize> wlt;
            for (mwSize q = 0; q < mapidx_len; ++q)
                if (distq[q] < maxdisq)
                    wlt.push_back(q);

            rowtot[j] = wlt.size();
            if (!wlt.empty())
            {
                for (auto x: wlt)
                    coltot[map[x] - 1] += 1;
                which1[j] = map[wlt[0]];
            }
        }
    }
}
