#pragma once
// headless benchmark (--bench)
#include "common.h"
#include "particles.h"
#include "scene.h"
#include "physics.h"

void Bench(int numParticles, float G, float softening, float dt, int numThreads, Mode mode = Mode::Static) {
   
    Particles ps;
    std::cout << "--------------------------------------" << std::endl;
    std::cout << "N = " << numParticles << std::endl;
    //random repeatable seed
    SetRandomSeed(42);
    
    //particle setup (same random call order as the AoS version, so the starting state is identical)
    ps.reserve(numParticles);

    for (int i = 0; i < numParticles; i++) {
        Vector2 pos = {RandomFloat(-500, 500), RandomFloat(-500, 500)};
        Vector2 vel = {RandomFloat(-10, 10), RandomFloat(-10, 10)};
        float mass = RandomFloat(1, 2);
        ps.add(pos, vel, mass, 2, WHITE);
    }

    //benchmark setup
    // accuracy check: this kernel vs the exact one, on the same starting positions
    // relErr = RMS error / RMS size over all particles (a single particle whose forces
    // nearly cancel can show a huge relative error on its own, so we don't use the max)
    PrepareGm(ps, G);
    double relErr = 0;
    if (std::getenv("NB_NOCHECK")) {             // skip the O(N^2) accuracy check (e.g. for clean profiler runs)
        if (gPrepare) gPrepare(ps, G);
        gKernel(ps, G, softening, 0, numParticles);
    } else {
        Particles ref = ps;
        ComputeAccelerations(ref, G, softening, 0, numParticles);
        if (gPrepare) gPrepare(ps, G);
        gKernel(ps, G, softening, 0, numParticles);
        double errSq = 0, magSq = 0;
        for (int i = 0; i < numParticles; i++) {
            double ex = ref.ax[i], ey = ref.ay[i];
            errSq += (ps.ax[i] - ex) * (ps.ax[i] - ex) + (ps.ay[i] - ey) * (ps.ay[i] - ey);
            magSq += ex * ex + ey * ey;
        }
        relErr = std::sqrt(errSq / magSq);
    }

    // pool mode: create the threads once, outside the timed loop
    std::unique_ptr<ThreadPool> pool;
    if (mode == Mode::Pool) pool = std::make_unique<ThreadPool>(numThreads);

    gEvals = 0;
    gPrepareSeconds = 0;
    auto start = std::chrono::steady_clock::now();
    // depends on N only (never threads) so every thread count runs the same steps -> same checksum
    int iterations = std::max(10, (int)(5.0e9 / ((double)numParticles * (numParticles - 1))));
    if (const char* it = std::getenv("NB_ITERS")) iterations = std::stoi(it);   // override, e.g. for profiling
    for (int i = 0; i < iterations; i++) {
        PhysicsStep(ps, G, softening, dt, numThreads, mode, pool.get());
    }

    auto end = std::chrono::steady_clock::now();
    double seconds = std::chrono::duration<double>(end - start).count();
    double secondsPerStep = seconds/iterations;
     

    
    std::cout << TextFormat("total time: %.9f", seconds) << std::endl;
    std::cout << TextFormat("ms per step: %.9f", (secondsPerStep * 1000)) << std::endl;
    std::cout << TextFormat("interactions per second: %.9f", ((double)numParticles * (numParticles - 1) / secondsPerStep)) << std::endl;

    // checksum: fingerprint of final positions, should match exactly across runs and optimizations
    double checksum = 0;
    for (size_t i = 0; i < ps.size(); i++) checksum += ps.x[i] + ps.y[i];
    std::cout << TextFormat("checksum: %.6f", checksum) << std::endl;

    // one machine-readable line per run, for run_s6.sh
    const char* modeName = mode == Mode::Static ? "static" : mode == Mode::Dynamic ? "dynamic" : "pool";
    std::cout << TextFormat("relative error vs exact (RMS): %.3e", relErr) << std::endl;
    // force evaluations actually done per step (N^2 for brute force, far fewer for Barnes-Hut)
    double evalsPerStep = gPrepare ? (double)gEvals / iterations : (double)numParticles * (numParticles - 1);
    std::cout << TextFormat("evaluations per step: %.0f (%.1f per particle)", evalsPerStep, evalsPerStep / numParticles) << std::endl;
    if (gPrepare) std::cout << TextFormat("tree build: %.3f ms per step (%.0f%% of the step, single-threaded)",
                                          gPrepareSeconds / iterations * 1000, 100 * gPrepareSeconds / seconds) << std::endl;
    std::cout << TextFormat("CSV,%s,%d,%d,%.6f,%.4f,%.6f,%s,%.3e,%.0f,%.2f", modeName, numThreads, numParticles,
                            secondsPerStep * 1000, (double)numParticles * (numParticles - 1) / secondsPerStep / 1e9, checksum,
                            gKernelName, relErr, evalsPerStep, gTheta) << std::endl;
}
