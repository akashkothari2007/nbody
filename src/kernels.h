#pragma once
// force kernels: scalar reference + hand-written NEON variants
#include "common.h"
#include "particles.h"

__attribute__((noinline))
void ComputeAccelerations(Particles& ps, float G, float softening, int start, int end) {
    #pragma clang fp reassociate(on)
    int n = ps.size();
    float eps2 = softening * softening; // hoisted: computed once, not N^2 times
    for (int i = start; i < end; i++) {
        float psx = ps.x[i]; // hoisted: p's position doesn't change inside the j loop
        float psy = ps.y[i];
        float ax = 0;
        float ay = 0;
        // no i == j check: with softening, the self-pair has dx = dy = 0, so it adds 0
        for (int j = 0; j < n; j++) {
            float dx = ps.x[j] - psx;
            float dy = ps.y[j] - psy;
            float distSq = dx * dx + dy * dy + eps2;
            float inv = 1.0f / (distSq * std::sqrt(distSq)); // ONE divide per pair
            float s = G * ps.mass[j] * inv;
            ax += dx * s;
            ay += dy * s;
        }
        ps.ax[i] = ax;
        ps.ay[i] = ay;
    }
}

// ---------------------------------------------------------------------------
// Session 7: hand-written NEON kernels. One body, compiled 5 ways (MODE picks the
// 1/(d*sqrt(d)) math), each wrapped in its own noinline function so it shows up
// by name in main.s and in the profiler.
// fill ps.gm = G * mass once (mass never changes), so the hot loop doesn't redo it per pair
void PrepareGm(Particles& ps, float G) {
    ps.gm.resize(ps.size());
    for (size_t i = 0; i < ps.size(); i++) ps.gm[i] = G * ps.mass[i];
}

enum { M_EXACT = 0, M_NODIV = 1, M_RSQRT0 = 2, M_RSQRT1 = 3, M_RSQRT2 = 4 };

template <int MODE>
static inline __attribute__((always_inline))
void NeonBody(Particles& ps, float G, float softening, int start, int end) {
    int n = ps.size();
    float eps2s = softening * softening;
    float32x4_t eps2 = vdupq_n_f32(eps2s);                      // [e,e,e,e]
    float32x4_t g    = vdupq_n_f32(G);                          // [G,G,G,G]
    for (int i = start; i < end; i++) {
        float32x4_t px = vdupq_n_f32(ps.x[i]);                  // this particle, in all 4 lanes
        float32x4_t py = vdupq_n_f32(ps.y[i]);
        float32x4_t ax = vdupq_n_f32(0.0f);                     // 4 partial sums (one per lane)
        float32x4_t ay = vdupq_n_f32(0.0f);
        int j = 0;
        for (; j + 4 <= n; j += 4) {                            // 4 j's per trip
            float32x4_t dx = vsubq_f32(vld1q_f32(&ps.x[j]), px);
            float32x4_t dy = vsubq_f32(vld1q_f32(&ps.y[j]), py);
            float32x4_t d  = vfmaq_f32(eps2, dx, dx);           // eps2 + dx*dx
            d = vfmaq_f32(d, dy, dy);                           //      + dy*dy

            float32x4_t inv;                                    // = 1 / (d * sqrt(d))
            if (MODE == M_EXACT) {
                inv = vdivq_f32(vdupq_n_f32(1.0f), vmulq_f32(d, vsqrtq_f32(d)));
            } else if (MODE == M_NODIV) {
                inv = vmulq_f32(d, vdupq_n_f32(1e-9f));         // DELETION TEST: wrong physics, cheap op, timing only
            } else {
                float32x4_t r = vrsqrteq_f32(d);                // rough 1/sqrt(d), ~8 bits
                if (MODE >= M_RSQRT1) r = vmulq_f32(r, vrsqrtsq_f32(vmulq_f32(d, r), r));  // Newton step: r *= (3 - d*r*r)/2
                if (MODE >= M_RSQRT2) r = vmulq_f32(r, vrsqrtsq_f32(vmulq_f32(d, r), r));
                inv = vmulq_f32(vmulq_f32(r, r), r);            // (1/sqrt(d))^3 = 1/(d*sqrt(d))
            }

            float32x4_t s = vmulq_f32(vmulq_f32(g, vld1q_f32(&ps.mass[j])), inv);   // G * m * inv
            ax = vfmaq_f32(ax, dx, s);                          // ax += dx * s
            ay = vfmaq_f32(ay, dy, s);
        }
        float sx = vaddvq_f32(ax);                              // sum the 4 lanes
        float sy = vaddvq_f32(ay);
        #pragma clang loop vectorize(disable) interleave(disable)
        for (; j < n; j++) {                                    // leftover j's (n not a multiple of 4), exact math
            float dx = ps.x[j] - ps.x[i], dy = ps.y[j] - ps.y[i];
            float d = dx * dx + dy * dy + eps2s;
            float s = G * ps.mass[j] / (d * std::sqrt(d));
            sx += dx * s; sy += dy * s;
        }
        ps.ax[i] = sx;
        ps.ay[i] = sy;
    }
}

// 1/(d*sqrt(d)) for each MODE, shared by the x4 kernels
template <int MODE>
static inline __attribute__((always_inline)) float32x4_t InvDist3(float32x4_t d) {
    if (MODE == M_EXACT) return vdivq_f32(vdupq_n_f32(1.0f), vmulq_f32(d, vsqrtq_f32(d)));
    if (MODE == M_NODIV) return vmulq_f32(d, vdupq_n_f32(1e-9f));
    float32x4_t r = vrsqrteq_f32(d);
    if (MODE >= M_RSQRT1) r = vmulq_f32(r, vrsqrtsq_f32(vmulq_f32(d, r), r));
    if (MODE >= M_RSQRT2) r = vmulq_f32(r, vrsqrtsq_f32(vmulq_f32(d, r), r));
    return vmulq_f32(vmulq_f32(r, r), r);
}

// Interleaved: 4 groups of 4 j's per trip (16 j's), each group with its OWN ax/ay
// accumulators, so the 4 "ax += ..." chains are independent and overlap in the pipeline.
template <int MODE, bool USE_GM = false>
static inline __attribute__((always_inline))
void NeonBodyX4(Particles& ps, float G, float softening, int start, int end) {
    int n = ps.size();
    float eps2s = softening * softening;
    float32x4_t eps2 = vdupq_n_f32(eps2s);
    float32x4_t g    = vdupq_n_f32(G);
    for (int i = start; i < end; i++) {
        float32x4_t px = vdupq_n_f32(ps.x[i]);
        float32x4_t py = vdupq_n_f32(ps.y[i]);
        float32x4_t ax[4], ay[4];                               // axA..axD, ayA..ayD
        for (int k = 0; k < 4; k++) { ax[k] = vdupq_n_f32(0.0f); ay[k] = vdupq_n_f32(0.0f); }
        int j = 0;
        for (; j + 16 <= n; j += 16) {
            for (int k = 0; k < 4; k++) {                       // fully unrolled by the compiler: 4 groups
                int jj = j + 4 * k;
                float32x4_t dx = vsubq_f32(vld1q_f32(&ps.x[jj]), px);
                float32x4_t dy = vsubq_f32(vld1q_f32(&ps.y[jj]), py);
                float32x4_t d  = vfmaq_f32(vfmaq_f32(eps2, dx, dx), dy, dy);
                float32x4_t gmj;
                if constexpr (USE_GM) gmj = vld1q_f32(&ps.gm[jj]);              // precomputed G*m: just a load
                else                  gmj = vmulq_f32(g, vld1q_f32(&ps.mass[jj]));  // G*m every pair
                float32x4_t s  = vmulq_f32(gmj, InvDist3<MODE>(d));
                ax[k] = vfmaq_f32(ax[k], dx, s);                // group k's own chain
                ay[k] = vfmaq_f32(ay[k], dy, s);
            }
        }
        // fold the 4 groups into one, then finish leftovers 4 at a time
        float32x4_t axs = vaddq_f32(vaddq_f32(ax[0], ax[1]), vaddq_f32(ax[2], ax[3]));
        float32x4_t ays = vaddq_f32(vaddq_f32(ay[0], ay[1]), vaddq_f32(ay[2], ay[3]));
        for (; j + 4 <= n; j += 4) {
            float32x4_t dx = vsubq_f32(vld1q_f32(&ps.x[j]), px);
            float32x4_t dy = vsubq_f32(vld1q_f32(&ps.y[j]), py);
            float32x4_t d  = vfmaq_f32(vfmaq_f32(eps2, dx, dx), dy, dy);
            float32x4_t gmj;
            if constexpr (USE_GM) gmj = vld1q_f32(&ps.gm[j]);
            else                  gmj = vmulq_f32(g, vld1q_f32(&ps.mass[j]));
            float32x4_t s  = vmulq_f32(gmj, InvDist3<MODE>(d));
            axs = vfmaq_f32(axs, dx, s);
            ays = vfmaq_f32(ays, dy, s);
        }
        float sx = vaddvq_f32(axs), sy = vaddvq_f32(ays);
        #pragma clang loop vectorize(disable) interleave(disable)
        for (; j < n; j++) {
            float dx = ps.x[j] - ps.x[i], dy = ps.y[j] - ps.y[i];
            float d = dx * dx + dy * dy + eps2s;
            float s = G * ps.mass[j] / (d * std::sqrt(d));
            sx += dx * s; sy += dy * s;
        }
        ps.ax[i] = sx;
        ps.ay[i] = sy;
    }
}

__attribute__((noinline)) void ComputeAccelerationsNeon(Particles& ps, float G, float sf, int s, int e) { NeonBody<M_EXACT>(ps, G, sf, s, e); }
__attribute__((noinline)) void K_nodiv (Particles& ps, float G, float sf, int s, int e) { NeonBody<M_NODIV >(ps, G, sf, s, e); }
__attribute__((noinline)) void K_rsqrt0(Particles& ps, float G, float sf, int s, int e) { NeonBody<M_RSQRT0>(ps, G, sf, s, e); }
__attribute__((noinline)) void K_rsqrt1(Particles& ps, float G, float sf, int s, int e) { NeonBody<M_RSQRT1>(ps, G, sf, s, e); }
__attribute__((noinline)) void K_rsqrt2(Particles& ps, float G, float sf, int s, int e) { NeonBody<M_RSQRT2>(ps, G, sf, s, e); }

__attribute__((noinline)) void K_neonx4  (Particles& ps, float G, float sf, int s, int e) { NeonBodyX4<M_EXACT >(ps, G, sf, s, e); }
__attribute__((noinline)) void K_nodivx4 (Particles& ps, float G, float sf, int s, int e) { NeonBodyX4<M_NODIV >(ps, G, sf, s, e); }
__attribute__((noinline)) void K_rsqrt0x4(Particles& ps, float G, float sf, int s, int e) { NeonBodyX4<M_RSQRT0>(ps, G, sf, s, e); }
__attribute__((noinline)) void K_rsqrt1x4(Particles& ps, float G, float sf, int s, int e) { NeonBodyX4<M_RSQRT1>(ps, G, sf, s, e); }
__attribute__((noinline)) void K_rsqrt2x4(Particles& ps, float G, float sf, int s, int e) { NeonBodyX4<M_RSQRT2>(ps, G, sf, s, e); }
__attribute__((noinline)) void K_neonx4gm  (Particles& ps, float G, float sf, int s, int e) { NeonBodyX4<M_EXACT,  true>(ps, G, sf, s, e); }
__attribute__((noinline)) void K_rsqrt0x4gm(Particles& ps, float G, float sf, int s, int e) { NeonBodyX4<M_RSQRT0, true>(ps, G, sf, s, e); }
