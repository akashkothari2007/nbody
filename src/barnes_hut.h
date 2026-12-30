#pragma once
// Barnes-Hut quadtree (flat, depth-first) + tree walk
#include "common.h"
#include "particles.h"

// ---------------------------------------------------------------------------
// Session 8: Barnes-Hut. Quadtree rebuilt every step, stored as ONE flat array in
// depth-first (pre-order) order: a node's first child is the very next element, and
// `next` = the index right after the node's whole subtree (where to jump to skip it).
struct BHNode {
    float cx, cy;    // center of mass of everything in this square
    float mass;      // total mass in this square
    float size;      // width of the square
    int first, count;// leaf only: particles gOrder[first .. first+count)
    int next;        // index after this node's subtree (skip target)
    bool leaf;
};
std::vector<BHNode> gNodes;
std::vector<int> gOrder;              // particle indices, rearranged by the build into tree (spatial) order
float gTheta = 0.5f;                  // opening angle: node is "far" if size/distance < theta
std::atomic<long long> gEvals{0};     // force evaluations done (to compare with N^2)
const int BH_LEAF = 1;                // max particles per leaf
const int BH_MAXDEPTH = 32;           // stops runaway splitting if particles sit on top of each other

static void BuildNode(const Particles& ps, int lo, int hi, float cx, float cy, float half, int depth) {
    int id = (int)gNodes.size();
    gNodes.push_back({});
    double m = 0, mx = 0, my = 0;
    for (int k = lo; k < hi; k++) { int p = gOrder[k]; m += ps.mass[p]; mx += ps.mass[p] * ps.x[p]; my += ps.mass[p] * ps.y[p]; }
    BHNode nd;
    nd.mass = (float)m;
    nd.cx = m > 0 ? (float)(mx / m) : cx;
    nd.cy = m > 0 ? (float)(my / m) : cy;
    nd.size = 2 * half;
    nd.first = lo; nd.count = hi - lo;
    nd.leaf = (hi - lo <= BH_LEAF) || depth >= BH_MAXDEPTH;
    nd.next = 0;
    gNodes[id] = nd;
    if (!nd.leaf) {
        // split the range into 4 quadrants in place: first by x, then each half by y
        auto b = gOrder.begin();
        int mid = (int)(std::partition(b + lo, b + hi, [&](int p) { return ps.x[p] < cx; }) - b);
        int q1  = (int)(std::partition(b + lo, b + mid, [&](int p) { return ps.y[p] < cy; }) - b);
        int q3  = (int)(std::partition(b + mid, b + hi, [&](int p) { return ps.y[p] < cy; }) - b);
        int r[5] = {lo, q1, mid, q3, hi};
        float h = half / 2;
        float ox[4] = {-h, -h, +h, +h}, oy[4] = {-h, +h, -h, +h};
        for (int c = 0; c < 4; c++)
            if (r[c + 1] > r[c]) BuildNode(ps, r[c], r[c + 1], cx + ox[c], cy + oy[c], h, depth + 1);
    }
    gNodes[id].next = (int)gNodes.size();   // everything after this was our subtree
}

// runs once per step, single-threaded, before the force threads start
void BuildTree(Particles& ps, float /*G*/) {
    int n = ps.size();
    gOrder.resize(n);
    for (int i = 0; i < n; i++) gOrder[i] = i;
    float minx = ps.x[0], maxx = ps.x[0], miny = ps.y[0], maxy = ps.y[0];
    for (int i = 1; i < n; i++) {
        minx = std::min(minx, ps.x[i]); maxx = std::max(maxx, ps.x[i]);
        miny = std::min(miny, ps.y[i]); maxy = std::max(maxy, ps.y[i]);
    }
    float half = std::max(maxx - minx, maxy - miny) * 0.5f * 1.0001f + 1e-3f;
    gNodes.clear();
    gNodes.reserve(2 * n + 16);
    BuildNode(ps, 0, n, (minx + maxx) * 0.5f, (miny + maxy) * 0.5f, half, 0);
}

// THE WALK: force on particle i, stackless thanks to the pre-order layout
static inline void BHForce(const Particles& ps, int i, float G, float eps2, float theta2,
                           float& axOut, float& ayOut, long long& evals) {
    float xi = ps.x[i], yi = ps.y[i];
    float ax = 0, ay = 0;
    int k = 0, nn = (int)gNodes.size();
    while (k < nn) {
        const BHNode& nd = gNodes[k];
        float dx = nd.cx - xi, dy = nd.cy - yi;
        float d2 = dx * dx + dy * dy;
        if (nd.leaf) {                                   // leaf: real particles, direct sum
            for (int t = nd.first; t < nd.first + nd.count; t++) {
                int p = gOrder[t];
                float ex = ps.x[p] - xi, ey = ps.y[p] - yi;
                float dd = ex * ex + ey * ey + eps2;
                float s = G * ps.mass[p] / (dd * std::sqrt(dd));
                ax += ex * s; ay += ey * s; evals++;
            }
            k = nd.next;                                 // done with this subtree
        } else if (nd.size * nd.size < theta2 * d2) {    // far enough: whole square = one particle
            float dd = d2 + eps2;
            float s = G * nd.mass / (dd * std::sqrt(dd));
            ax += dx * s; ay += dy * s; evals++;
            k = nd.next;                                 // skip its children
        } else {
            k = k + 1;                                   // too close: open it (first child is next)
        }
    }
    axOut = ax; ayOut = ay;
}

// SORTED = walk particles in tree order (spatial neighbours one after another) instead of index order
template <bool SORTED>
static void BHKernel(Particles& ps, float G, float softening, int start, int end) {
    float eps2 = softening * softening, theta2 = gTheta * gTheta;
    long long evals = 0;
    for (int idx = start; idx < end; idx++) {
        int i = SORTED ? gOrder[idx] : idx;
        BHForce(ps, i, G, eps2, theta2, ps.ax[i], ps.ay[i], evals);
    }
    gEvals += evals;
}
__attribute__((noinline)) void K_bh      (Particles& ps, float G, float sf, int s, int e) { BHKernel<false>(ps, G, sf, s, e); }
__attribute__((noinline)) void K_bhsorted(Particles& ps, float G, float sf, int s, int e) { BHKernel<true >(ps, G, sf, s, e); }

using PrepareFn = void (*)(Particles&, float);
PrepareFn gPrepare = nullptr;         // per-step setup the kernel needs (BH: build the tree)
double gPrepareSeconds = 0;           // total time spent in gPrepare during the timed loop
