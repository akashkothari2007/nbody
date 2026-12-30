# N-body galaxy simulator: CPU performance case study

Gravitational N-body simulation in C++ on Apple Silicon, optimized from **~4,800 to ~117,000 particles at 60 fps** (24x more particles) through memory layout, SIMD, multithreading and a Barnes-Hut tree. Every speedup is backed by profiling, hardware counters and the generated assembly.

![two galaxies colliding](docs/img/collision.gif)

## Results

**Particles simulated at 60 fps** (physics step under 16.7 ms):

| Version | Particles |
|---|---|
| `-O2` baseline, 1 core | ~4,800 |
| Optimized brute force, 15 threads | **36,125** |
| Barnes-Hut, 15 threads | **116,945** |

**Brute-force throughput, step by step:**

| Change | Interactions / s | Speedup |
|---|---|---|
| `-O2` baseline (array of structs, 1 core) | 1.38 B | 1x |
| Struct of arrays, one divide per pair, hoisting | 1.75 B | 1.3x |
| 4 independent accumulators (unblocks the SIMD reduction) | 5.0 B | 3.6x |
| Hand-written NEON, `rsqrt` estimate, precomputed `G·m` (1 core) | 6.76 B | 4.9x |
| 15 threads, thread pool + dynamic work chunks | **64.9 B** | **~47x** |

**Barnes-Hut** (O(N log N) quadtree, θ = 0.5) overtakes brute force at N ≈ 10k and is **11x faster at N = 128k**, with the gap widening as N grows.

Hardware: MacBook Pro, Apple M5 Pro (5 performance + 10 efficiency cores), clang `-O2`. The ~4,800 baseline is computed from the measured 1.38 B interactions/s.

![optimization journey](docs/img/journey.png)

## Optimizations

**Memory layout.** A memory mountain and stride test on this machine (~117 GiB/s from cache, ~81 GiB/s from RAM per core; ~0.26 ns per streamed load vs ~81 ns random) showed the force loop's bandwidth demand well under supply: the loop is compute-bound. Struct of arrays still mattered because it packs only `x`, `y`, `mass` (12 B per pair instead of 36 B) and makes the loop vectorizable.

**Dependency chains.** After SoA the loop was already 4-wide SIMD, yet only 1.27x faster: the force sum was a single in-order chain, since floating-point adds can't be reordered by default. Allowing reassociation (`#pragma clang fp reassociate`) split it into independent accumulators: **3.6x**.

**Single-core kernel (hand-written ARM NEON).** Measured cycles per interaction match the bound computed from the instruction mix:
- 1 accumulator: **1.05 cycles**, latency-bound by the add chain (one 4-cycle add per 4 pairs).
- 4 accumulators: **0.94 cycles**, bound by the 4 FP pipes and the sqrt/divide unit.
- `rsqrt` estimate (no Newton step) + precomputed `G·m`: **0.68 cycles**, within 2% of the FP-pipe bound (44 FP instructions per 16 pairs ÷ 4 pipes).

A Newton refinement step cost more FP instructions than it saved. Skipping it costs 0.3% force error, which is negligible next to the integrator's timestep error (energy drift is unchanged).

![kernels vs bounds](docs/img/kernels.png)

**Multithreading.** With 5 performance and 10 efficiency cores, the scaling ceiling is ~5 + 10 × 0.6 ≈ 11x. A static split degrades at 15 threads (one delayed slice stalls the whole step). Dynamic 64-particle chunks claimed through an atomic counter balance the load automatically, and a persistent thread pool removes per-step thread creation, which matters for small N (1.5x at N = 1k). Final: **10.7–11.7x on 15 threads**, with identical checksums at every thread count.

![thread scaling](docs/img/threads.png)

**Barnes-Hut.** The quadtree is rebuilt every step as one flat array in depth-first order, so the walk needs no stack: opening a node moves to the next element, and skipping a node jumps to a stored `next` index. At θ = 0.5 each particle evaluates ~200 nodes instead of N. Each evaluation costs ~30x more than in the brute-force kernel (scalar, branchy, dependent loads); hardware counters show **38% of issued work discarded on branch mispredicts** vs ~0.4% for brute force. Walking particles in spatial order makes memory access and branches more predictable: **1.9x**. At 15 threads the single-threaded tree build becomes the Amdahl bottleneck.

![barnes-hut crossover](docs/img/barnes_hut.png)

| θ (N = 64k) | ms / step | Evaluations / particle | Force error |
|---|---|---|---|
| 0.2 | 26.3 | 923 | 0.24% |
| 0.5 | 8.7 | 198 | 1.7% |
| 1.0 | 7.0 | 60 | 7.7% |

## Method

- Hot spots from Instruments Time Profiler; cycle breakdowns (useful work, execution/data stalls, front-end stalls, mispredicts) from Instruments CPU Counters.
- Cycles per interaction = instructions per interaction (counted from the assembly) ÷ IPC, compared against per-unit, dependency-chain and memory bounds.
- Every run is checked: fixed-seed position checksum (bit-identical across thread counts), RMS error vs. the exact kernel for approximate math, and energy drift in the GUI.

## Next steps

- Barnes-Hut: group walks with interaction lists (one tree walk per bucket of particles, then a branch-free SIMD loop over the list) to remove the mispredicts, plus a parallel tree build.
- Brute force is at its FP-pipe floor; further gains need fewer interactions or a GPU (CUDA).

## Build and run

macOS on Apple Silicon (NEON kernels) with raylib (`brew install raylib`).

```bash
make
./nbody                                                        # two colliding galaxies, exact forces
./nbody --kernel rsqrt0x4gm --threads 15 --particles 36000     # fastest brute force
./nbody --kernel bhsorted --threads 15 --particles 117000      # Barnes-Hut (optional --theta 0.5)
```

Headless benchmark: `./nbody --bench THREADS [static|dynamic|pool] [KERNEL] [THETA]` (e.g. `make bench`).

## Reproducing the benchmarks

```bash
bash bench/threads.sh           # static vs dynamic vs pool, 1..15 threads
bash bench/kernels.sh           # every kernel on 1 core: cycles, instructions, IPC, error
bash bench/kernels_threaded.sh  # exact vs rsqrt kernel, 1..15 threads
bash bench/barnes_hut.sh        # crossover, theta sweep, per-core rate, particle order
bash bench/max_particles.sh     # largest N at 60 fps
make memtests && ./build/mountain && ./build/stride   # memory mountain + stride test
```

Measured results are in `bench/results/`.

## Layout

```
src/
  main.cpp        GUI + command line
  particles.h     particle storage (struct of arrays)
  kernels.h       force kernels: scalar reference + hand-written NEON variants
  threading.h     thread pool, static / dynamic work splitting
  barnes_hut.h    quadtree build + walk
  physics.h       kernel selection + leapfrog integration step
  scene.h         galaxy setup, energy
  bench.h         headless benchmark
bench/            experiment scripts, memory microbenchmarks, results
docs/img/         charts and demo
media/recordings/ simulation recordings
```
