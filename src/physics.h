#pragma once
// kernel selection + one leapfrog physics step
#include "common.h"
#include "particles.h"
#include "threading.h"
#include "kernels.h"
#include "barnes_hut.h"

// which force kernel the physics uses (picked by --bench T mode KERNEL)
using KernelFn = void (*)(Particles&, float, float, int, int);
KernelFn gKernel = ComputeAccelerations;
const char* gKernelName = "exact";

bool SetKernel(const std::string& k) {
    gPrepare = nullptr;
    if (k == "bh")       { gKernel = K_bh;       gKernelName = "bh";       gPrepare = BuildTree; return true; }
    if (k == "bhsorted") { gKernel = K_bhsorted; gKernelName = "bhsorted"; gPrepare = BuildTree; return true; }
    if (k == "exact")  { gKernel = ComputeAccelerations;     gKernelName = "exact";  return true; }
    if (k == "neon")   { gKernel = ComputeAccelerationsNeon; gKernelName = "neon";   return true; }
    if (k == "nodiv")  { gKernel = K_nodiv;   gKernelName = "nodiv";  return true; }
    if (k == "rsqrt0") { gKernel = K_rsqrt0;  gKernelName = "rsqrt0"; return true; }
    if (k == "rsqrt1") { gKernel = K_rsqrt1;  gKernelName = "rsqrt1"; return true; }
    if (k == "rsqrt2") { gKernel = K_rsqrt2;  gKernelName = "rsqrt2"; return true; }
    if (k == "neonx4")   { gKernel = K_neonx4;   gKernelName = "neonx4";   return true; }
    if (k == "nodivx4")  { gKernel = K_nodivx4;  gKernelName = "nodivx4";  return true; }
    if (k == "rsqrt0x4") { gKernel = K_rsqrt0x4; gKernelName = "rsqrt0x4"; return true; }
    if (k == "rsqrt1x4") { gKernel = K_rsqrt1x4; gKernelName = "rsqrt1x4"; return true; }
    if (k == "rsqrt2x4") { gKernel = K_rsqrt2x4; gKernelName = "rsqrt2x4"; return true; }
    if (k == "neonx4gm")   { gKernel = K_neonx4gm;   gKernelName = "neonx4gm";   return true; }
    if (k == "rsqrt0x4gm") { gKernel = K_rsqrt0x4gm; gKernelName = "rsqrt0x4gm"; return true; }
    return false;
}
void PhysicsStep(Particles& ps, float G, float softening, float dt, int numThreads=1,
                 Mode mode=Mode::Static, ThreadPool* pool=nullptr) {
    int n = ps.size();
    // leapfrog: half kick + drift (old acceleration)
    for (int i = 0; i < n; i++) {
        ps.vx[i] += ps.ax[i] * (dt/2);
        ps.vy[i] += ps.ay[i] * (dt/2);
        ps.x[i] += ps.vx[i] * dt;
        ps.y[i] += ps.vy[i] * dt;
    }

    // recompute accelerations at the new positions
    if (gPrepare) {                     // e.g. rebuild the Barnes-Hut tree (serial part of the step)
        auto t0 = std::chrono::steady_clock::now();
        gPrepare(ps, G);
        gPrepareSeconds += std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    }
    if (mode == Mode::Static) {
        // spawn per step, equal slices
        std::vector<std::thread> threads;
        for (int t = 0; t < numThreads; t++) {
            int start = (long long)t * n / numThreads;
            int end   = (long long)(t + 1) * n / numThreads;
            threads.emplace_back(gKernel, std::ref(ps), G, softening, start, end);
        }
        for (std::thread& th : threads) th.join();   // join ALL before reading results
    } else {
        // dynamic chunks: every worker grabs the next CHUNK particles until none are left,
        // so fast cores just end up doing more chunks than slow ones
        std::atomic<int> next{0};
        auto work = [&ps, &next, G, softening, n] {
            while (true) {
                int start = next.fetch_add(CHUNK);
                if (start >= n) break;
                gKernel(ps, G, softening, start, std::min(start + CHUNK, n));
            }
        };
        if (mode == Mode::Dynamic) {
            // spawn per step
            std::vector<std::thread> threads;
            for (int t = 0; t < numThreads; t++) threads.emplace_back(work);
            for (std::thread& th : threads) th.join();
        } else {
            // pool: threads already exist, just hand each one the same work loop
            for (int t = 0; t < numThreads; t++) pool->addTask(work);
            pool->waitAll();                          // barrier before the second kick
        }
    }

    // second half kick (new acceleration)
    for (int i = 0; i < n; i++) {
        ps.vx[i] += ps.ax[i] * (dt/2);
        ps.vy[i] += ps.ay[i] * (dt/2);
    }
}
