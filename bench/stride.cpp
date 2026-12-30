#include <iostream>
#include <vector>
#include <chrono>
#include <cstdint>
#include <numeric>
#include <random>
#include <algorithm>

// average nanoseconds per load when reading every `stride`-th element
double nsPerLoad(const std::vector<uint32_t>& data, size_t stride, uint32_t& sum) {
    size_t n = data.size();
    size_t loadsPerPass = n / stride;
    size_t passes = std::max<size_t>(1, (64ull * 1024 * 1024) / loadsPerPass); // ~64M loads total
    auto start = std::chrono::steady_clock::now();
    for (size_t p = 0; p < passes; p++)
        for (size_t i = 0; i < n; i += stride) sum += data[i];
    auto end = std::chrono::steady_clock::now();
    double ns = std::chrono::duration<double, std::nano>(end - start).count();
    return ns / (double)(passes * loadsPerPass);
}

int main() {
    uint32_t sum = 0;

    // EXPERIMENTS 1 + 2: stride sweep, small array (fits in cache) vs big array (RAM)
    for (size_t bytes : {256ull * 1024, 64ull * 1024 * 1024}) {
        std::vector<uint32_t> data(bytes / 4, 1);
        std::cout << "=== array " << bytes / 1024 << " KB ===\n";
        for (size_t stride = 1; stride <= 64; stride *= 2)
            std::cout << "stride " << stride << " (" << stride * 4 << " B apart): "
                      << nsPerLoad(data, stride, sum) << " ns/load\n";
    }

    // EXPERIMENT 3: random jumps. Each element holds the index of the next one to visit,
    // in shuffled order, so every load depends on the previous one and nothing is predictable.
    size_t n = 64ull * 1024 * 1024 / 4;
    std::vector<uint32_t> next(n), order(n);
    std::iota(order.begin(), order.end(), 0);
    std::shuffle(order.begin() + 1, order.end(), std::mt19937(42));
    for (size_t i = 0; i < n; i++) next[order[i]] = order[(i + 1) % n];

    size_t loads = 10'000'000;
    uint32_t idx = 0;
    auto start = std::chrono::steady_clock::now();
    for (size_t i = 0; i < loads; i++) idx = next[idx];
    auto end = std::chrono::steady_clock::now();
    double ns = std::chrono::duration<double, std::nano>(end - start).count();
    std::cout << "=== random jumps through 64 MB: " << ns / loads << " ns/load ===\n";

    std::cout << "(ignore) " << sum << " " << idx << "\n";  // keeps the compiler honest
}